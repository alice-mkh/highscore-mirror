// This file is part of Highscore. License: GPL-3.0-or-later

using GL;

public class Highscore.GLDisplay : Gtk.GLArea {
    public signal void invalidated ();

    public Game game { get; construct; }
    public bool secondary { get; construct; }

    public int top_inset { get; set; }
    public int bottom_inset { get; set; }
    public int left_inset { get; set; }
    public int right_inset { get; set; }

    public bool loading { get; set; }

    private unowned Runner _runner;
    public unowned Runner runner {
        get { return _runner; }
        set {
            if (runner != null) {
                runner.dmabuf_changed.disconnect (update_dmabuf);
                runner.loading_snapshot.disconnect (show_snapshot);

                runner.disconnect (redraw_id);
                redraw_id = 0;
            }

            _runner = value;

            if (runner != null) {
                runner.dmabuf_changed.connect (update_dmabuf);
                runner.loading_snapshot.connect (show_snapshot);

                redraw_id = runner.redraw.connect (() => {
                    if (will_clear_snapshot)
                        set_screen_set (runner.screen_set);

                    process_frames ();

                    if (will_clear_snapshot) {
                        enable_frame_history = true;
                        will_clear_snapshot = false;
                        snapshot_frame = null;
                    }

                    invalidate_and_queue_render ();
                });

                process_frames ();

                set_screen_set (runner.screen_set);

                update_dmabuf ();
            }

            invalidate_and_queue_render ();
        }
    }

    private ScreenSet screen_set;
    private Screen[]? screens;
    private VideoFilterPlatform filter_platform;

    private bool screens_changed;

    private bool context_recreated;
    private bool will_clear_snapshot;

    private GLVertexArray vertex_array;
    private GLVertexBuffer vertex_buffer;
    private GLElementBuffer element_buffer;
    private GLShader prepare_shader;

    private Frame? snapshot_frame;

    private bool blurred;

    private class FrameData {
        public Frame frame;
        public GLTexture texture;
        public GLFramebuffer[] framebuffers;
        public bool invalidated;
        public bool is_snapshot;

        public FrameData (GLTexture texture, int n) {
            this.texture = texture;
            framebuffers = {};
            invalidated = true;

            set_n_screens (n);
        }

        public bool size_equal (FrameData other_frame) {
            if (texture.width != other_frame.texture.width)
                return false;

            if (texture.height != other_frame.texture.height)
                return false;

            if (framebuffers.length != other_frame.framebuffers.length)
                return false;

            for (int i = 0; i < framebuffers.length; i++) {
                var f1 = framebuffers[i];
                var f2 = other_frame.framebuffers[i];

                if (f1.width != f2.width || f1.height != f2.height)
                    return false;
            }

            return true;
        }

        public void set_n_screens (int n) {
            if (n > framebuffers.length) {
                for (int i = framebuffers.length; i < n; i++)
                    framebuffers += new GLFramebuffer ();
            } else if (n < framebuffers.length) {
                framebuffers = framebuffers[:n];
            }

            invalidated = true;
        }
    }

    private FrameData? current_frame;
    private FrameData?[] frame_history;
    private bool enable_frame_history;

    private GLFramebuffer? history_framebuffer;
    private FrameData?[] next_history_frames;

    private GLShader? blit_shader;
    private GLShader? finalize_shader;

    private ScreenLayout screen_layout;
    private ScreenLayout? prev_screen_layout;
    private Adw.SpringAnimation screen_layout_animation;

    private ulong redraw_id;
    private ulong screen_layout_id;

    private GameSettings settings;

    private ulong filter_settings_changed_cb_id;

    private bool filter_changed;
    private bool prepare_filter_recreated;
    private bool filter_settings_changed;

    private VideoFilter video_filter;
    private VideoFilter? last_filter;
    public string console_video_filter_name { get; set; }
    public string handheld_video_filter_name { get; set; }
    public bool crop_overscan { get; set; }
    public DeinterlacingMode deinterlacing { get; set; }
    public bool color_correction { get; set; }
    public bool interframe_blending { get; set; }
    public TVSignal tv_signal { get; set; }
    public double tv_brightness { get; set; }
    public double tv_contrast { get; set; }
    public double tv_sharpness { get; set; }
    public double tv_saturation { get; set; }
    public double tv_tint { get; set; }
    public double tv_noise { get; set; }
    public CRTMask crt_mask { get; set; }
    public double crt_blending { get; set; }

    private GLTexture[]? dmabuf_textures;

    private int last_frame_number;

    public GLDisplay (Game game, bool secondary) {
        Object (game: game, secondary: secondary);
    }

    construct {
        settings = game.get_settings ();

        settings.bind_property ("console-video-filter", this, "console-video-filter-name", SYNC_CREATE);
        settings.bind_property ("handheld-video-filter", this, "handheld-video-filter-name", SYNC_CREATE);
        settings.bind_property ("crop-overscan", this, "crop-overscan", SYNC_CREATE);
        settings.bind_property ("deinterlacing", this, "deinterlacing", SYNC_CREATE);
        settings.bind_property ("color-correction", this, "color-correction", SYNC_CREATE);
        settings.bind_property ("interframe-blending", this, "interframe-blending", SYNC_CREATE);
        settings.bind_property ("tv-signal", this, "tv-signal", SYNC_CREATE);
        settings.bind_property ("tv-brightness", this, "tv-brightness", SYNC_CREATE);
        settings.bind_property ("tv-contrast", this, "tv-contrast", SYNC_CREATE);
        settings.bind_property ("tv-sharpness", this, "tv-sharpness", SYNC_CREATE);
        settings.bind_property ("tv-saturation", this, "tv-saturation", SYNC_CREATE);
        settings.bind_property ("tv-tint", this, "tv-tint", SYNC_CREATE);
        settings.bind_property ("tv-noise", this, "tv-noise", SYNC_CREATE);
        settings.bind_property ("crt-blending", this, "crt-blending", SYNC_CREATE);
        settings.bind_property ("crt-mask", this, "crt-mask", SYNC_CREATE);

        notify["console-video-filter-name"].connect (update_filter_name);
        notify["handheld-video-filter-name"].connect (update_filter_name);
        notify["deinterlacing"].connect (update_filter);
        notify["interframe-blending"].connect (update_filter);
        notify["color-correction"].connect (invalidate_prepare_filter);
        notify["crop-overscan"].connect (invalidate_prepare_filter);
        notify["tv-signal"].connect (update_tv_filter);
        notify["tv-brightness"].connect (update_tv_filter);
        notify["tv-contrast"].connect (update_tv_filter);
        notify["tv-saturation"].connect (update_tv_filter);
        notify["tv-sharpness"].connect (update_tv_filter);
        notify["tv-tint"].connect (update_tv_filter);
        notify["tv-noise"].connect (update_tv_filter);
        notify["crt-mask"].connect (update_tv_filter);
        notify["crt-blending"].connect (update_tv_filter);
        notify["top-inset"].connect (invalidate_and_queue_render);
        notify["bottom-inset"].connect (invalidate_and_queue_render);
        notify["left-inset"].connect (invalidate_and_queue_render);
        notify["right-inset"].connect (invalidate_and_queue_render);
        notify["loading"].connect (invalidate_and_queue_render);

        screen_layout_animation = new Adw.SpringAnimation (
            this, 0, 1,
            new Adw.SpringParams (1, 1, 800),
            new Adw.CallbackAnimationTarget (value => {
                invalidate_and_queue_render ();

                // FIXME: If the drag gesture is active, runner needs a notify
            })
        );
        screen_layout_animation.epsilon /= 10;
        screen_layout_animation.done.connect (() => prev_screen_layout = null);

        enable_frame_history = true;

        filter_platform = UNKNOWN;

        var effective = get_effective_filter ();
        if (unlikely (effective != null)) {
            filter_settings_changed_cb_id =
                settings.filter_changed[effective].connect (filter_settings_changed_cb);
        }

        auto_render = false;
    }

    ~GLDisplay () {
        if (filter_settings_changed_cb_id > 0)
            settings.disconnect (filter_settings_changed_cb_id);
    }

    private void update_dmabuf () {
        if (unlikely (!get_realized ()))
            return;

        make_current ();

        if (unlikely (runner != null)) {
            var dmabufs = runner.get_dmabufs ();

            if (dmabufs == null) {
                dmabuf_textures = null;
                next_history_frames = {};
            } else {
                dmabuf_textures = {};
                next_history_frames = {};

                foreach (var dmabuf in dmabufs) {
                    dmabuf_textures += new GLTexture.from_dmabuf (dmabuf);
                    next_history_frames += null;
                }
            }
        }

        invalidate_and_queue_render ();
    }

    private string? get_effective_filter () {
        if (unlikely (screen_set == null))
            return null;

        var category = filter_platform.get_category ();

        string name;

        if (category == CONSOLE)
            name = console_video_filter_name;
        else if (category == HANDHELD)
            name = handheld_video_filter_name;
        else
            assert_not_reached ();

        return VideoFilterUtils.get_effective_filter (filter_platform, name);
    }

    private VideoFilter create_filter (string name) {
        var registry = VideoFilterRegistry.get_instance ();

        var desc = registry.get_filter (name);
        if (unlikely (desc == null)) {
            warning ("No such filter: %s, using nearest instead", name);

            return create_filter ("nearest");
        }

        return new VideoFilter (
            desc, filter_platform, deinterlacing, interframe_blending
        );
    }

    private inline void apply_filter_settings () {
        if (unlikely (video_filter == null))
            return;

        var filter_name = video_filter.description.name;

        Variant values;

        if (VideoFilterUtils.is_tv_filter (filter_name)) {
            bool is_crt = VideoFilterUtils.is_crt_filter (filter_name);

            values = VideoFilterUtils.create_tv_settings (
                is_crt, tv_signal, tv_brightness, tv_contrast, tv_saturation,
                tv_sharpness, tv_tint, tv_noise, crt_mask, crt_blending
            );
        } else {
            values = settings.get_filter_settings_values (filter_name);
        }

        video_filter.apply_settings (values);
    }

    private void filter_settings_changed_cb () {
        filter_settings_changed = true;
        update_filter ();
    }

    private void update_filter_name () {
        var effective = get_effective_filter () ?? "nearest";

        if (filter_settings_changed_cb_id > 0) {
            settings.disconnect (filter_settings_changed_cb_id);
            filter_settings_changed_cb_id = 0;
        }

        filter_settings_changed_cb_id =
            settings.filter_changed[effective].connect (filter_settings_changed_cb);

        update_filter ();
    }

    private void update_filter () {
        string current_name = null;
        if (video_filter != null)
            current_name = video_filter.name;

        var new_name = get_effective_filter () ?? "nearest";

        if (current_name == new_name &&
            video_filter != null &&
            deinterlacing == video_filter.deinterlacing &&
            interframe_blending == video_filter.interframe_blending &&
            filter_platform == video_filter.platform) {
            if (filter_settings_changed) {
                apply_filter_settings ();
                filter_settings_changed = false;
                invalidate_and_queue_render ();
            }

            return;
        }

        last_filter = video_filter;
        video_filter = create_filter (new_name);

        apply_filter_settings ();

        filter_changed = true;
        filter_settings_changed = false;

        invalidate_all_frames ();
        invalidate_and_queue_render ();
    }

    private void update_tv_filter () {
        var effective = get_effective_filter ();

        if (effective == null || !VideoFilterUtils.is_tv_filter (effective))
            return;

        filter_settings_changed = true;
        update_filter ();
    }

    private void update_filter_platform () {
        if (unlikely (screen_set == null))
            filter_platform = UNKNOWN;
        else
            filter_platform = screen_set.get_filter_platform ();

        update_filter ();
        invalidate_and_queue_render ();
    }

    private void set_screen_layout (ScreenLayout layout, bool animate) {
        if (screen_layout_animation.state == PLAYING)
            screen_layout_animation.skip ();

        screens_changed = true;

        if (!animate || WidgetUtils.get_reduce_motion (this)) {
            screen_layout = layout;
            prev_screen_layout = null;
            invalidate_and_queue_render ();
            return;
        }

        prev_screen_layout = screen_layout;
        screen_layout = layout;

        screen_layout_animation.play ();
    }

    private void update_history () {
        int length = 0;

        if (likely (video_filter != null))
            length = video_filter.get_history_length ();

        // These frames we get for free, so keep them around
        if (likely (runner != null))
            length = int.max (length, runner.get_frames ().length - 1);

        set_history_length (length);
    }

    private void set_history_length (int length) {
        if (frame_history.length == length)
            return;

        if (length < frame_history.length) {
            frame_history = frame_history[:length];
            return;
        }

        int n = length - frame_history.length;
        for (int i = 0; i < n; i++)
            frame_history += null;
    }

    private void clear_history () {
        for (int i = 0; i < frame_history.length; i++)
            frame_history[i] = null;

        for (int i = 0; i < next_history_frames.length; i++)
            next_history_frames[i] = null;

        if (likely (video_filter != null))
            video_filter.invalidate_all ();

        update_history ();
    }

    private void invalidate_prepare_filter () {
        if (likely (video_filter != null))
            video_filter.invalidate_all ();

        invalidate_all_frames ();
        invalidate_and_queue_render ();
    }

    private void maybe_recreate_frame_framebuffers (FrameData frame, Screen[] screens) {
        var filter_mode = video_filter.filter_mode;
        var wrap_mode = video_filter.wrap_mode;
        bool recreated = false;

        for (int i = 0; i < screens.length; i++) {
            var screen = screens[i];

            int w = (int) Math.ceil (frame.texture.width * screen.area.size.width);
            int h = (int) Math.ceil (frame.texture.height * screen.area.size.height);

            if (w == frame.framebuffers[i].width &&
                h == frame.framebuffers[i].height) {
                continue;
            }

            frame.framebuffers[i].bind ();
            frame.framebuffers[i].create_texture (
                w, h, filter_mode, filter_mode, wrap_mode, RGBA8
            );

            recreated = true;
        }

        GLFramebuffer.unbind ();

        frame.invalidated |= recreated;
    }

    private FrameData create_frame (GLTexture texture) {
        return new FrameData (texture, screens.length);
    }

    private void copy_frame (FrameData src, ref FrameData? dest) {
        if (unlikely (dest == null)) {
            dest = create_frame (new GLTexture ());
            dest.texture.bind ();
            dest.texture.set_storage (
                src.texture.width, src.texture.height,
                RGBA8, GL_RGBA
            );
            dest.texture.set_params (NEAREST, NEAREST, EDGE);
            GLTexture.unbind ();
        }

        if (unlikely (history_framebuffer == null))
            history_framebuffer = new GLFramebuffer ();

        if (unlikely (blit_shader == null)) {
            var blit_src = ResourceUtils.load_to_string (
                "/app/drey/Highscore/display/blit.glsl"
            );

            try {
                blit_shader = new GLShader (
                    context, { blit_src }, { "blit.glsl" }
                );
            } catch (GLShaderError e) {
                error ("Error in the blit shader: %s", e.message);
            }
        }

        blit_shader.bind ();
        blit_shader.set_attribute_pointer ("position", 2, GL_FLOAT);
        blit_shader.set_attribute_pointer ("texCoord", 2, GL_FLOAT);

        history_framebuffer.bind ();
        history_framebuffer.attach_texture (dest.texture);
        GLFramebuffer.unbind ();

        src.texture.bind ();
        GLUtils.set_active_texture (0);
        blit_shader.set_uniform_int ("u_source", 0);

        history_framebuffer.bind (GL_DRAW_FRAMEBUFFER);
        glViewport (
            0, 0, history_framebuffer.width, history_framebuffer.height
        );

        glClearColor (0.0f, 0.0f, 0.0f, 1.0f);
        glClear (GL_COLOR_BUFFER_BIT);

        element_buffer.draw ();

        GLFramebuffer.unbind (GL_DRAW_FRAMEBUFFER);
        history_framebuffer.release_texture ();

        GLTexture.unbind ();
        GLShader.unbind ();

        attach_buffers ();

        dest.frame = current_frame.frame;

        dest.invalidated = true;
    }

    public override void css_changed (Gtk.CssStyleChange change) {
        base.css_changed (change);

        invalidate_and_queue_render ();
    }

    public override void map () {
        base.map ();

        invalidate_and_queue_render ();
    }

    public override void realize () {
        base.realize ();

        make_current ();

        if (unlikely (get_error () != null))
            return;

        vertex_array = new GLVertexArray ();
        vertex_array.bind ();

        vertex_buffer = new GLVertexBuffer ();
        vertex_buffer.bind ();
        vertex_buffer.set_data ({
             0,  1,
             1,  1,
             1,  0,
             0,  0,
        });

        element_buffer = new GLElementBuffer ();
        element_buffer.bind ();
        element_buffer.set_data ({
            0, 1, 2,
            2, 3, 0
        });

        context_recreated = true;

        update_dmabuf ();
        invalidate_all_frames ();

        get_native ().get_surface ().notify["scale"].connect (invalidate_and_queue_render);
    }

    public override void unrealize () {
        get_native ().get_surface ().notify["scale"].disconnect (invalidate_and_queue_render);

        make_current ();

        if (unlikely (get_error () != null)) {
            base.unrealize ();
            return;
        }

        video_filter.unrealize ();
        last_filter = null;
        filter_changed = true;

        vertex_array = null;
        vertex_buffer = null;
        element_buffer = null;
        prepare_shader = null;

        current_frame = null;
        frame_history = {};
        history_framebuffer = null;

        blit_shader = null;
        finalize_shader = null;

        base.unrealize ();
    }

    private void invalidate_all_frames () {
        if (current_frame != null)
            current_frame.invalidated = true;

        foreach (var frame in next_history_frames) {
            if (frame != null)
                frame.invalidated = true;
        }

        foreach (var frame in frame_history) {
            if (frame != null)
                frame.invalidated = true;
        }
    }

    public override bool render (Gdk.GLContext context) {
        var gl_error = get_error ();
        if (unlikely (gl_error != null))
            critical (gl_error.message);

        if (unlikely (context_recreated)) {
            if (snapshot_frame != null)
                process_frame (snapshot_frame, true);
            else
                process_frames ();
        }

        uint frames_elapsed;
        int frame_number = 0;

        if (current_frame != null)
            frame_number = current_frame.frame.frame_number;

        if (frame_number < 0 || last_frame_number < 0)
            frames_elapsed = 0;
        else if (frame_number >= last_frame_number)
            frames_elapsed = frame_number - last_frame_number;
        else
            frames_elapsed = SharedVideoBuffer.MAX_FRAME_NUMBER - last_frame_number + frame_number;

        last_frame_number = frame_number;

        if (unlikely (filter_changed)) {
            if (last_filter != null) {
                last_filter.unrealize ();
                last_filter = null;
            }

            try {
                video_filter.realize (context);
            } catch (Error e) {
                if (get_effective_filter () == "nearest") {
                    // Nearest is our fallback shader. If it's broken, nothing we can do
                    error ("%s", e.message);
                } else {
                    warning ("%s", e.message);
                    video_filter = create_filter ("nearest");

                    try {
                        video_filter.realize (context);
                    } catch (Error e2) {
                        error ("%s", e2.message);
                    }
                }
            }

            update_history ();
        }

        glClearColor (0.0f, 0.0f, 0.0f, 0.0f);
        glClear (GL_COLOR_BUFFER_BIT);

        if (unlikely (current_frame == null))
            return Gdk.EVENT_STOP;

        video_filter.start_frame (frames_elapsed, blurred);
        draw_frame ();

        glFlush ();

        video_filter.end_frame (frames_elapsed);

        filter_changed = false;
        screens_changed = false;
        context_recreated = false;

        return Gdk.EVENT_STOP;
    }

    private void process_frames () {
        if (unlikely (runner == null || !get_realized ()))
            return;

        var frames = runner.get_frames ();

        for (int i = frames.length - 1; i >= 0; i--) {
            var frame = frames[i];

            if (frame == null)
                continue;

            if (current_frame != null && !current_frame.is_snapshot) {
                int old_number = current_frame.frame.frame_number;
                int new_number = frame.frame_number;
                int delta = new_number - old_number;
                int threshold = (int) SharedVideoBuffer.MAX_FRAME_NUMBER / 2;

                if (delta > threshold)
                    continue;

                if (delta <= 0 && delta > -threshold)
                    continue;
            }

            process_frame (frame, false);
        }
    }

    private void process_frame (Frame frame, bool is_snapshot) {
        make_current ();

        if (frame.texture != null) {
            if (enable_frame_history && frame_history.length > 0) {
                var last_frame = frame_history[frame_history.length - 1];

                for (int i = frame_history.length - 1; i > 0; i--)
                    frame_history[i] = frame_history[i - 1];

                frame_history[0] = current_frame;

                if (last_frame != null &&
                    current_frame != null &&
                    !last_frame.size_equal (current_frame)) {
                    last_frame.invalidated = true;
                    attach_buffers ();
                }

                current_frame = last_frame;
            }

            if (current_frame == null)
                current_frame = create_frame (new GLTexture ());

            if (current_frame.texture.is_dmabuf)
                current_frame.texture = new GLTexture ();

            current_frame.texture.bind ();
            current_frame.texture.upload (frame.texture);
            GLTexture.unbind ();

            current_frame.frame = frame;
            current_frame.is_snapshot = is_snapshot;
            current_frame.invalidated = true;
        } else if (frame.dmabuf >= 0) {
            FrameData last_texture_frame = null;
            bool needs_copy = false;

            if (enable_frame_history && frame_history.length > 0) {
                if (frame_history.length >= dmabuf_textures.length) {
                    last_texture_frame = frame_history[frame_history.length - 1];

                    // Cycle non-dmabuf frames, the last frame in there will go
                    // right after dmabuf frames and we'll copy the last dmabuf
                    // frame contents into it
                    for (int i = frame_history.length - 1; i > dmabuf_textures.length - 1; i--) {
                        if (frame_history[i - 1] == null)
                            continue;

                        frame_history[i] = frame_history[i - 1];
                    }

                    needs_copy = true;
                }

                int last_dmabuf_index = int.min (
                    dmabuf_textures.length - 2, frame_history.length - 1
                );

                // If it's -1, we only have one dmabuf texture,
                // no need to cycle anything
                if (last_dmabuf_index >= 0) {
                    var last_dmabuf_frame = frame_history[last_dmabuf_index];

                    // Now cycle dmabuf frames. If some in there aren't dmabuf yet,
                    // that's fine, we'll keep cycling them until they are current
                    // frame, at which point they will be converted to dmabuf.
                    for (int i = last_dmabuf_index; i > 0; i--)
                        frame_history[i] = frame_history[i - 1];

                    frame_history[0] = current_frame;
                    current_frame = last_dmabuf_frame;
                }
            }

            bool last_frame_copied = false;

            if (current_frame != null && !current_frame.texture.is_dmabuf) {
                if (needs_copy) {
                    copy_frame (current_frame, ref next_history_frames[frame.dmabuf]);
                    last_frame_copied = true;
                } else {
                    current_frame.texture = dmabuf_textures[frame.dmabuf];
                }
            }

            if (current_frame == null)
                current_frame = create_frame (dmabuf_textures[frame.dmabuf]);

            current_frame.frame = frame;
            current_frame.is_snapshot = is_snapshot;
            current_frame.invalidated = true;

            if (needs_copy) {
                if (last_texture_frame != null &&
                    next_history_frames[frame.dmabuf] != null &&
                    !last_texture_frame.size_equal (next_history_frames[frame.dmabuf])) {
                    maybe_recreate_frame_framebuffers (last_texture_frame, screens);
                    attach_buffers ();
                    last_texture_frame.invalidated = true;
                }

                frame_history[dmabuf_textures.length - 1] = next_history_frames[frame.dmabuf];
                next_history_frames[frame.dmabuf] = last_texture_frame;

                if (!last_frame_copied)
                    copy_frame (current_frame, ref next_history_frames[frame.dmabuf]);
            }
        }
    }

    private inline Hs.Border get_effective_overscan (FrameData frame) {
        if (crop_overscan)
            return frame.frame.overscan;

        return { 0, 0, 0, 0 };
    }

    private float get_effective_aspect_ratio (FrameData frame) {
        return (float) frame.frame.aspect_ratio;
    }

    private void draw_first_pass (
        FrameData frame,
        ScreenSet screen_set,
        Screen[] screens,
        ScreenLayout.Result[] layout_result
    ) {
        var overscan = get_effective_overscan (frame);

        prepare_shader.bind ();
        prepare_shader.set_attribute_pointer ("position", 2, GL_FLOAT);
        prepare_shader.set_attribute_pointer ("texCoord", 2, GL_FLOAT);

        Graphene.Matrix mvp = {};
        mvp.init_identity ();
        mvp.scale (2, 2, 1);
        mvp.translate ({ -1, -1, 0 });

        prepare_shader.set_uniform_bool ("u_flipped", frame.frame.flipped);
        prepare_shader.set_uniform_matrix ("u_mvp", mvp);

        prepare_shader.set_uniform_bool (
            "u_swizzleRB", frame.texture.get_need_rb_swizzle ()
        );

        var category = filter_platform.get_category ();
        if (category == CONSOLE) {
            Graphene.Vec4 overscan_vec = {};
            overscan_vec.init (
                overscan.left, overscan.top,
                overscan.right, overscan.bottom
            );

            prepare_shader.set_uniform_vec4 ("u_overscan", overscan_vec);
            prepare_shader.set_uniform_int (
                "u_overscanMode", (int) video_filter.overscan_mode
            );

            prepare_shader.set_uniform_bool ("u_correctColors", false);

            prepare_shader.set_uniform_bool (
                "u_grayscale",
                !video_filter.handle_colorburst && frame.frame.colorburst.is_grayscale ()
            );
        } else /* HANDHELD */ {
            prepare_shader.set_uniform_vec4 ("u_overscan", Graphene.Vec4.zero ());
            prepare_shader.set_uniform_int ("u_overscanMode", (int) VideoFilterOverscanMode.CLAMP);

            prepare_shader.set_uniform_bool (
                "u_correctColors", color_correction && !video_filter.handle_color_correction
            );

            prepare_shader.set_uniform_bool ("u_grayscale", false);
        }

        for (int i = 0; i < screens.length; i++) {
            var screen = screens[i];
            var result = layout_result[i];

            if (!result.visible)
                continue;

            frame.texture.bind ();

            GLUtils.set_active_texture (0);
            frame.texture.set_params (NEAREST, NEAREST, EDGE);
            prepare_shader.set_uniform_int ("u_source", 0);

            Graphene.Vec2 source_size = {};
            source_size.init (frame.texture.width, frame.texture.height);
            prepare_shader.set_uniform_vec2 ("u_sourceSize", source_size);

            Graphene.Vec2 position = {}, size = {};
            position.init (screen.area.origin.x, screen.area.origin.y);
            size.init (screen.area.size.width, screen.area.size.height);

            prepare_shader.set_uniform_vec2 ("u_screenPosition", position);
            prepare_shader.set_uniform_vec2 ("u_screenSize", size);

            screen_set.setup_filter (prepare_shader, screen.id);

            frame.framebuffers[i].bind (GL_DRAW_FRAMEBUFFER);
            glViewport (
                0, 0, frame.framebuffers[i].width, frame.framebuffers[i].height
            );

            glClearColor (0.0f, 0.0f, 0.0f, 1.0f);
            glClear (GL_COLOR_BUFFER_BIT);

            element_buffer.draw ();

            GLFramebuffer.unbind (GL_DRAW_FRAMEBUFFER);
            GLTexture.unbind ();
        }

        GLShader.unbind ();

        frame.invalidated = false;
    }

    private void draw_frame () {
        if (unlikely ((screens_changed || context_recreated) && screens != null)) {
            if (current_frame != null)
                current_frame.set_n_screens (screens.length);

            foreach (var frame in next_history_frames) {
                if (frame == null)
                    continue;

                frame.set_n_screens (screens.length);
            }

            foreach (var frame in frame_history) {
                if (frame == null)
                    continue;

                frame.set_n_screens (screens.length);
            }
        }

        int scale = (int) Math.ceil (get_native ().get_surface ().scale);
        int widget_width = get_width () * scale;
        int widget_height = get_height () * scale;

        var effective_overscan = get_effective_overscan (current_frame);
        var normalized_overscan = NormalizedOverscan (
            effective_overscan, current_frame.texture.width, current_frame.texture.height
        );

        double[] opacities;
        var layout_result = ScreenLayout.interpolate (
            prev_screen_layout,
            screen_layout,
            screen_layout_animation.value,
            {
                widget_width,
                widget_height,
                top_inset * scale,
                bottom_inset * scale,
                left_inset * scale,
                right_inset * scale,
            },
            get_effective_aspect_ratio (current_frame),
            normalized_overscan,
            screens,
            out opacities
        );

        assert (screens.length == layout_result.length);

        if (unlikely (prepare_filter_recreated || context_recreated)) {
            create_prepare_shader ();
            prepare_filter_recreated = false;
        }

        maybe_recreate_frame_framebuffers (current_frame, screens);

        foreach (var frame in frame_history) {
            if (frame != null && frame.invalidated)
                maybe_recreate_frame_framebuffers (frame, screens);
        }

        int dmabuf = current_frame.frame.dmabuf;
        if (dmabuf >= 0 && next_history_frames[dmabuf] != null)
            maybe_recreate_frame_framebuffers (next_history_frames[dmabuf], screens);

        attach_buffers ();

        VideoFilter.ScreenSize[] sizes = {};

        for (int i = 0; i < screens.length; i++) {
            var result = layout_result[i];

            int w = current_frame.framebuffers[i].width;
            int h = current_frame.framebuffers[i].height;

            VideoFilter.ScreenSize size = {
                w, h,
                (int) Math.floor (result.width * w / (double) (
                    w - effective_overscan.left - effective_overscan.right
                )),
                (int) Math.floor (result.height * h / (double) (
                    h - effective_overscan.top - effective_overscan.bottom
                )),
                (float) screens[i].get_effective_aspect_ratio (
                    get_effective_aspect_ratio (current_frame),
                    NormalizedOverscan.empty ()
                ),
                result.angle
            };
            sizes += size;
        }

        video_filter.resize (
            sizes, current_frame.frame.interlacing, (float) scale
        );

        int[] indices = new int[screens.length];
        for (int i = 0; i < screens.length; i++)
            indices[i] = i;

        qsort_with_data<int> (indices, sizeof (int), (a, b) => {
            if (opacities[a] < opacities[b])
                return -1;
            if (opacities[a] > opacities[b])
                return 1;
            return 0;
        });

        render_first_pass (layout_result);

        var transforms = calculate_transforms (
            widget_width, widget_height, layout_result, indices
        );

        render_filter_passes (
            widget_width, widget_height, layout_result, indices, transforms
        );

        render_final_pass (layout_result, opacities, indices, transforms);
    }

    private void render_first_pass (ScreenLayout.Result[] layout_result) {
        if (current_frame != null && current_frame.invalidated)
            draw_first_pass (current_frame, screen_set, screens, layout_result);

        foreach (var frame in frame_history) {
            if (frame == null || !frame.invalidated)
                continue;

            draw_first_pass (frame, screen_set, screens, layout_result);
        }

        attach_buffers ();
    }

    private Gsk.Transform?[] calculate_transforms (
        int widget_width,
        int widget_height,
        ScreenLayout.Result[] layout_result,
        int[] indices
    ) {
        Gsk.Transform?[] transforms = {};

        int scale = (int) Math.ceil (get_native ().get_surface ().scale);

        for (int i = 0; i < screens.length; i++) {
            var result = layout_result[indices[i]];

            if (!result.visible) {
                transforms += null;
                continue;
            }

            var transform = new Gsk.Transform ();
            transform = transform.translate ({ -1, 1 });
            transform = transform.scale (2, -2);
            transform = transform.scale (1.0f / widget_width, 1.0f / widget_height);

            float top = top_inset * scale;
            float bottom = bottom_inset * scale;
            float left = left_inset * scale;
            float right = right_inset * scale;

            float x = Math.ceilf (left + (widget_width - left - right) / 2.0f);
            float y = Math.ceilf (top + (widget_height - top - bottom) / 2.0f);

            transform = transform.translate ({ x, y });
            transform = transform.rotate (result.angle);
            transform = transform.translate ({ -x, -y });

            transform = transform.transform (result.transform);
            transform = transform.scale (result.width, result.height);

            Graphene.Rect rect = {{ 0, 0 }, { 1, 1 }};
            var transformed_rect = transform.transform_bounds (rect);

            if (!transformed_rect.intersection ({{ -1, -1 }, { 2, 2 }}, null)) {
                transforms += null;
                continue;
            }

            transforms += transform;
        }

        return transforms;
    }

    private void render_filter_passes (
        int widget_width,
        int widget_height,
        ScreenLayout.Result[] layout_result,
        int[] indices,
        Gsk.Transform?[] transforms
    ) {
        video_filter.set_metadata (crop_overscan);

        GLFramebuffer[] buffers = {};

        for (int j = 0; j < screens.length; j++)
            buffers += current_frame.framebuffers[j];

        video_filter.set_frame_data (0, buffers, current_frame.frame);

        for (int i = 0; i < video_filter.get_history_length (); i++) {
            var frame = frame_history[i];

            if (frame == null) {
                video_filter.clear_frame_data (1 + i);
                continue;
            }

            buffers = {};

            for (int j = 0; j < screens.length; j++)
                buffers += frame.framebuffers[j];

            video_filter.set_frame_data (1 + i, buffers, frame.frame);
        }

        for (int pass = 0; pass < video_filter.n_passes; pass++) {
            video_filter.bind (pass);

            var frames = video_filter.get_pass_history_length (pass);

            for (int i = 0; i < screens.length; i++) {
                if (transforms[i] == null)
                    continue;

                for (int frame = frames; frame >= 0; frame--) {
                    if (!video_filter.get_frame_invalidated (frame, pass, indices[i]))
                        continue;

                    video_filter.start_render (frame, pass, indices[i]);
                    element_buffer.draw ();
                    video_filter.end_render (frame, pass, indices[i]);
                }
            }

            video_filter.unbind (pass);
        }

        attach_buffers ();
        glViewport (0, 0, widget_width, widget_height);
    }

    private void render_final_pass (
        ScreenLayout.Result[] layout_result,
        double[] opacities,
        int[] indices,
        Gsk.Transform?[] transforms
    ) {
        if (unlikely (finalize_shader == null)) {
            var src = ResourceUtils.load_to_string (
                "/app/drey/Highscore/display/finalize.glsl"
            );

            try {
                finalize_shader = new GLShader (context, { src }, { "finalize.glsl" });
            } catch (GLShaderError e) {
                error ("Error in the finalize shader: %s", e.message);
            }
        }

        finalize_shader.bind ();
        finalize_shader.set_attribute_pointer ("position", 2, GL_FLOAT);
        finalize_shader.set_attribute_pointer ("texCoord", 2, GL_FLOAT);

        GLUtils.set_active_texture (0);

        var overscan = get_effective_overscan (current_frame);
        Graphene.Vec4 overscan_vec = {};
        overscan_vec.init (
            overscan.left, overscan.top,
            overscan.right, overscan.bottom
        );

        for (int i = 0; i < screens.length; i++) {
            if (transforms[i] == null)
                continue;

            var result = layout_result[indices[i]];
            double opacity = opacities[indices[i]];
            var mvp = transforms[i].to_matrix ();
            var fb = video_filter.get_output (indices[i]);

            fb.bind_texture ();

            Graphene.Vec2 original_size = {}, source_size = {}, output_size = {};
            original_size.init (
                current_frame.framebuffers[indices[i]].width,
                current_frame.framebuffers[indices[i]].height
            );
            source_size.init (
                video_filter.get_viewport_width (indices[i]),
                video_filter.get_viewport_height (indices[i])
            );
            output_size.init (result.width, result.height);

            finalize_shader.set_uniform_int ("u_source", 0);
            finalize_shader.set_uniform_matrix ("u_mvp", mvp);
            finalize_shader.set_uniform_float ("u_opacity", (float) opacity);
            finalize_shader.set_uniform_vec2 ("u_originalSize", original_size);
            finalize_shader.set_uniform_vec2 ("u_sourceSize", source_size);
            finalize_shader.set_uniform_vec2 ("u_outputSize", output_size);
            finalize_shader.set_uniform_vec4 ("u_overscan", overscan_vec);
            finalize_shader.set_uniform_int (
                "u_overscanMode", (int) video_filter.overscan_mode
            );

            element_buffer.draw ();

            GLTexture.unbind ();
        }

        GLShader.unbind ();
    }

    private void transform_coords_do (
        int? screen_id,
        double in_x,
        double in_y,
        out Screen? out_screen,
        out double out_x,
        out double out_y
    ) {
        if (unlikely (current_frame == null)) {
            out_screen = null;
            out_x = -1;
            out_y = -1;
            return;
        }

        int scale = (int) Math.ceil (get_native ().get_surface ().scale);
        int widget_width = get_width () * scale;
        int widget_height = get_height () * scale;

        float top = top_inset * scale;
        float bottom = bottom_inset * scale;
        float left = left_inset * scale;
        float right = right_inset * scale;

        var overscan = get_effective_overscan (current_frame);
        var normalized_overscan = NormalizedOverscan (
            overscan, current_frame.texture.width, current_frame.texture.height
        );

        var layout_info = ScreenLayout.interpolate (
            prev_screen_layout,
            screen_layout,
            screen_layout_animation.value,
            {
                widget_width,
                widget_height,
                top,
                bottom,
                left,
                right,
            },
            get_effective_aspect_ratio (current_frame),
            normalized_overscan,
            screens,
            null
        );

        // Reverse direction since the last screen will end up drawn at the top
        for (int i = layout_info.length - 1; i >= 0; i--) {
            var transform = new Gsk.Transform ();

            if (screen_id != null && screen_id != screens[i].id)
                continue;

            transform = transform.scale (1 / layout_info[i].width, 1 / layout_info[i].height);
            transform = transform.transform (layout_info[i].transform.invert ());

            float x = Math.roundf (left + (widget_width - left - right) / 2.0f);
            float y = Math.roundf (top + (widget_height - top - bottom) / 2.0f);

            transform = transform.translate ({ x, y });
            transform = transform.rotate (-layout_info[i].angle);
            transform = transform.translate ({ -x, -y });

            transform = transform.scale (scale, scale);

            var point = transform.transform_point ({ (float) in_x, (float) in_y });

            point.x = normalized_overscan.left + point.x * (
                1.0f - normalized_overscan.left - normalized_overscan.right
            );
            point.y = normalized_overscan.top + point.y * (
                1.0f - normalized_overscan.top - normalized_overscan.bottom
            );

            if (screen_id == null &&
                (point.x < normalized_overscan.left ||
                 point.x > 1 - normalized_overscan.right ||
                 point.y < normalized_overscan.top ||
                 point.y > 1 - normalized_overscan.bottom)) {
                continue;
            }

            out_screen = screens[i];
            out_x = point.x.clamp (0, 1);
            out_y = point.y.clamp (0, 1);
            return;
        }

        out_screen = null;
        out_x = -1;
        out_y = -1;
    }

    public Screen? find_screen (double x, double y) {
        if (unlikely (screens == null))
            return null;

        Screen? ret;
        transform_coords_do (null, x, y, out ret, null, null);
        return ret;
    }

    public void transform_coords (int screen_id, double x, double y, out double out_x, out double out_y) {
        transform_coords_do (screen_id, x, y, null, out out_x, out out_y);
    }

    public void show_snapshot (Snapshot snapshot) {
        try {
            enable_frame_history = false;

            clear_history ();

            snapshot_frame = snapshot.get_frame ();

            if (likely (get_realized ()))
                process_frame (snapshot_frame, true);

            invalidate_and_queue_render ();
        } catch (Error e) {
            critical ("Failed to show snapshot: %s", e.message);
        }

        set_screen_set (ScreenSet.create (DISPLAY, null, snapshot));
    }

    public void clear_snapshot (bool now) {
        if (runner == null)
            return;

        if (now) {
            enable_frame_history = true;

            snapshot_frame = null;

            if (likely (get_realized ()))
                process_frames ();

            set_screen_set (runner.screen_set);

            invalidate_and_queue_render ();
        } else {
            will_clear_snapshot = true;
        }
    }

    public void clear () {
        current_frame = null;
        set_screen_set (null);

        clear_history ();
        invalidate_and_queue_render ();
    }

    private void set_screen_set (ScreenSet? new_screen_set) {
        if (screen_set != null) {
            screen_set.disconnect (screen_layout_id);
            screen_layout_id = 0;

            screen_set.filter_changed.disconnect (invalidate_prepare_filter);
            screen_set.filter_platform_changed.disconnect (update_filter_platform);
        }

        screen_set = new_screen_set;
        screens_changed = true;

        if (screen_set != null) {
            screens = screen_set.get_screens ();

            if (secondary) {
                set_screen_layout (screen_set.secondary_layout ?? new SingleLayout (0), false);

                screen_layout_id = screen_set.secondary_layout_changed.connect (animate => {
                    set_screen_layout (screen_set.secondary_layout ?? new SingleLayout (0), animate);
                });
            } else {
                set_screen_layout (screen_set.layout, false);

                screen_layout_id = screen_set.layout_changed.connect (animate => {
                    set_screen_layout (screen_set.layout, animate);
                });
            }

            screen_set.filter_changed.connect (invalidate_prepare_filter);
            screen_set.filter_platform_changed.connect (update_filter_platform);
        } else {
            screens = {};
            set_screen_layout (new SingleLayout (0), false);
        }

        prepare_filter_recreated = true;

        invalidate_all_frames ();
        update_filter_platform ();
    }

    private void create_prepare_shader () {
        var shared = ResourceUtils.load_to_string (
            "/app/drey/Highscore/display/prepare.glsl"
        );

        string main;

        var filenames = new GenericArray<string> ();
        filenames.add ("prepare.glsl");

        try {
            var path = screen_set.get_filter_path ();
            var file = File.new_for_uri (@"resource://$path");

            main = GLUtils.preprocess_glsl (file, filenames);
        } catch (Error e) {
            error ("Failed to read platform shader: %s", e.message);
        }

        try {
            prepare_shader = new GLShader (
                context, { shared, "\n", main }, filenames.data
            );
        } catch (GLShaderError e) {
            error ("Error in platform shader: %s", e.message);
        }
    }

    private Gdk.Texture get_screen_texture (FrameData data, int index) {
        var fb = data.framebuffers[index];

        var builder = new Gdk.GLTextureBuilder ();
        builder.context = context;
        builder.format = R8G8B8X8;
        builder.width = (int) Math.ceil (fb.width);
        builder.height = (int) Math.ceil (fb.height);
        builder.id = fb.get_texture_id ();

        return builder.build (null, null);
    }

    public Gdk.Texture? get_raw_texture (int which) {
        if (runner == null)
            return null;

        var frames = runner.get_frames ();
        if (frames.length <= which)
            return null;

        var frame = frames[which];
        if (frame == null)
            return null;

        if (frame.texture != null)
            return frame.texture;

        if (frame.dmabuf >= 0) {
            if (dmabuf_textures == null)
                return null;

            var texture = dmabuf_textures[frame.dmabuf];

            var builder = new Gdk.GLTextureBuilder ();
            builder.context = context;
            builder.format = R8G8B8;
            builder.width = texture.width;
            builder.height = texture.height;
            builder.id = texture.get_id ();

            // We could return this already, but let's make it static
            var gdk_texture = builder.build (null, null);

            uint8[] pixels = new uint8[texture.width * texture.height * 4];
            gdk_texture.download (pixels, texture.width * 4);
            var bytes = new Bytes.take (pixels);

            return new Gdk.MemoryTexture (
                texture.width, texture.height,
                B8G8R8A8_PREMULTIPLIED,
                bytes, texture.width * 4
            );
        }

        return null;
    }

    private Gsk.RenderNode? take_unscaled_screenshot () {
        if (unlikely (current_frame == null))
            return null;

        var screenshot_screen_set = ScreenSet.create (SCREENSHOT, screen_set.runner, screen_set.snapshot);
        var screens = screenshot_screen_set.get_screens ();

        ScreenLayout screen_layout;

        if (secondary)
            screen_layout = screenshot_screen_set.secondary_layout ?? new SingleLayout (0);
        else
            screen_layout = screenshot_screen_set.layout;

        var overscan = get_effective_overscan (current_frame);

        float screenshot_width, screenshot_height;

        screen_layout.measure (
            current_frame.texture.width - overscan.left - overscan.right,
            current_frame.texture.height - overscan.top - overscan.bottom,
            screens,
            out screenshot_width, out screenshot_height
        );

        screenshot_width = Math.roundf (screenshot_width);
        screenshot_height = Math.roundf (screenshot_height);

        var normalized_overscan = NormalizedOverscan (
            overscan, current_frame.texture.width, current_frame.texture.height
        );

        var layout_result = screen_layout.layout (
            {
                screenshot_width,
                screenshot_height,
                0, 0, 0, 0,
            },
            current_frame.texture.width / (float) current_frame.texture.height,
            normalized_overscan,
            screens
        );

        make_current ();

        var frame_data = new FrameData (current_frame.texture, screens.length);
        maybe_recreate_frame_framebuffers (frame_data, screens);

        draw_first_pass (frame_data, screenshot_screen_set, screens, layout_result);

        var snapshot = new Gtk.Snapshot ();

        for (int i = 0; i < screens.length; i++) {
            var result = layout_result[i];

            if (!result.visible)
                continue;

            var texture = get_screen_texture (frame_data, i);

            snapshot.save ();

            snapshot.translate ({
                screenshot_width / 2.0f, screenshot_height / 2.0f
            });
            snapshot.rotate (result.angle);
            snapshot.translate ({
                -screenshot_width / 2.0f, -screenshot_height / 2.0f
            });

            snapshot.transform (result.transform);
            snapshot.translate ({ -overscan.left, -overscan.top });

            Graphene.Rect rect = {
                { 0, 0 },
                {
                    result.width + overscan.left + overscan.right,
                    result.height + overscan.top + overscan.bottom
                }
            };

            snapshot.push_clip ({
                { overscan.left, overscan.top },
                { result.width, result.height }
            });

            snapshot.append_texture (texture, rect);

            snapshot.pop ();
            snapshot.restore ();
        }

        return snapshot.free_to_node ();
    }

    public Graphene.Rect? get_display_bounds () {
        if (unlikely (current_frame == null || current_frame.texture == null))
            return null;

        int widget_width = get_width ();
        int widget_height = get_height ();

        var overscan = get_effective_overscan (current_frame);
        var normalized_overscan = NormalizedOverscan (
            overscan, current_frame.texture.width, current_frame.texture.height
        );

        float top = top_inset;
        float bottom = bottom_inset;
        float left = left_inset;
        float right = right_inset;

        var layout_result = ScreenLayout.interpolate (
            prev_screen_layout,
            screen_layout,
            screen_layout_animation.value,
            {
                widget_width,
                widget_height,
                top,
                bottom,
                left,
                right,
            },
            get_effective_aspect_ratio (current_frame),
            normalized_overscan,
            screens,
            null
        );

        Graphene.Rect? bounds = null;

        for (int i = 0; i < screens.length; i++) {
            var result = layout_result[i];
            if (!result.visible)
                continue;

            Graphene.Rect screen_bounds = {};
            screen_bounds.init (0, 0, 1, 1);

            var transform = new Gsk.Transform ();

            float x = Math.roundf (left + (widget_width - left - right) / 2.0f);
            float y = Math.roundf (top + (widget_height - top - bottom) / 2.0f);

            transform = transform.translate ({ x, y });
            transform = transform.rotate (result.angle);
            transform = transform.translate ({ -x, -y });

            transform = transform.transform (result.transform);
            transform = transform.scale (result.width, result.height);

            screen_bounds = transform.transform_bounds (screen_bounds);

            if (!screen_bounds.intersection ({{ 0, 0 }, { widget_width, widget_height }}, out screen_bounds))
                continue;

            if (bounds == null)
                bounds = screen_bounds;
            else
                bounds = bounds.union (screen_bounds);
        }

        return bounds;
    }

    private Gsk.RenderNode? take_filtered_screenshot () {
        if (unlikely (current_frame == null))
            return null;

        var bounds = get_display_bounds ();
        if (unlikely (bounds == null))
            return null;

        var snapshot = new Gtk.Snapshot ();
        int scale = (int) Math.ceil (get_native ().get_surface ().scale);

        bounds.origin.x *= scale;
        bounds.origin.y *= scale;
        bounds.size.width *= scale;
        bounds.size.height *= scale;

        bounds = bounds.round_extents ();
        snapshot.push_clip (bounds);
        snapshot.scale (scale, scale);
        this.snapshot (snapshot);
        snapshot.pop ();

        return snapshot.free_to_node ();
    }

    public Gsk.RenderNode? take_screenshot (ScreenshotType type) {
        switch (type) {
            case UNSCALED:
                return take_unscaled_screenshot ();
            case FILTERED:
                return take_filtered_screenshot ();
            default:
                assert_not_reached ();
        }
    }

    private inline void invalidate_and_queue_render () {
        if (loading)
            return;

        queue_render ();
        invalidated ();
    }

    public void set_blurred (bool blurred) {
        this.blurred = blurred;

        if (unlikely (video_filter == null))
            return;

        if (!video_filter.description.handle_blur)
            return;

        video_filter.invalidate_all ();

        invalidate_all_frames ();
        invalidate_and_queue_render ();
    }
}
