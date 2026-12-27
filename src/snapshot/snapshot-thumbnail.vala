// This file is part of Highscore. License: GPL-3.0-or-later

using GL;

public class Highscore.SnapshotThumbnail : Gtk.GLArea {
    public bool secondary { get; set; }

    private unowned Snapshot _snapshot;
    public new unowned Snapshot snapshot {
        get { return _snapshot; }
        set {
            _snapshot = value;

            if (snapshot != null && snapshot.has_state ()) {
                var game = snapshot.manager.game;

                screen_set = snapshot.platform.create_screen_set (
                    THUMBNAIL, game, null, snapshot
                );

                screen_set.notify["has-placeholder"].connect (update_placeholder);
                screen_set.notify["placeholder-icon-name"].connect (update_placeholder);

                update_placeholder ();

                if (secondary) {
                    set_screen_layout (screen_set.secondary_layout ?? new SingleLayout (0));

                    screen_set.secondary_layout_changed.connect (animate => {
                        set_screen_layout (screen_set.secondary_layout ?? new SingleLayout (0));
                    });
                } else {
                    set_screen_layout (screen_set.layout);

                    screen_set.layout_changed.connect (animate => {
                        set_screen_layout (screen_set.layout);
                    });
                }

                screens = screen_set.get_screens ();

                try {
                    frame = snapshot.get_frame ();
                    frame_changed = true;
                } catch (Error e) {
                    critical ("Failed to show snapshot: %s", e.message);
                }

                screen_set.filter_changed.connect (() => {
                    platform_filter_changed = true;
                    queue_render ();
                });

                settings = game.get_settings ();
                settings.bind_property ("console-video-filter", this, "console-video-filter", SYNC_CREATE);
                settings.bind_property ("handheld-video-filter", this, "handheld-video-filter", SYNC_CREATE);
                settings.bind_property ("crop-overscan", this, "crop-overscan", SYNC_CREATE);
                settings.bind_property ("color-correction", this, "color-correction", SYNC_CREATE);

                notify["console-video-filter"].connect (() => {
                    platform_filter_changed = true;
                    queue_render ();
                });

                notify["handheld-video-filter"].connect (() => {
                    platform_filter_changed = true;
                    queue_render ();
                });

                notify["crop-overscan"].connect (() => {
                    platform_filter_changed = true;
                    queue_render ();
                });

                notify["color-correction"].connect (() => {
                    platform_filter_changed = true;
                    queue_render ();
                });

                platform_filter_changed = true;
                platform_filter_recreated = true;
            }

            queue_render ();
        }
    }

    private GameSettings settings;

    public string console_video_filter { get; set; }
    public string handheld_video_filter { get; set; }
    public bool crop_overscan { get; set; }
    public bool color_correction { get; set; }

    public bool has_placeholder { get; private set; }
    public string placeholder_icon_name { get; private set; }

    private bool platform_filter_changed;
    private bool platform_filter_recreated;

    private Frame? frame;
    private bool frame_changed;

    private ScreenSet screen_set;
    private Screen[]? screens;
    private ScreenLayout screen_layout;
    private bool screen_layout_changed;

    private bool context_recreated;

    private GLVertexArray vertex_array;
    private GLVertexBuffer vertex_buffer;
    private GLElementBuffer element_buffer;
    private GLShader platform_shader;
    private GLShader shader;
    private GLTexture texture;
    private GLFramebuffer framebuffer;

    construct {
        overflow = HIDDEN;

        auto_render = false;
    }

    static construct {
        set_css_name ("snapshot-thumbnail");
    }

    private void set_screen_layout (ScreenLayout layout) {
        screen_layout = layout;
        screen_layout_changed = true;
        queue_render ();
    }

    private void update_placeholder () {
        has_placeholder = screen_set != null && screen_set.has_placeholder;

        if (has_placeholder)
            placeholder_icon_name = screen_set.placeholder_icon_name;
    }

    public override void css_changed (Gtk.CssStyleChange change) {
        base.css_changed (change);

        queue_render ();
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

        texture = new GLTexture ();

        var shader_path = "/app/drey/Highscore/snapshot/thumbnail.glsl";
        var shader_src = ResourceUtils.load_to_string (shader_path);

        try {
            shader = new GLShader (
                get_context (), { shader_src }, { "thumbnail.glsl" }
            );
        } catch (GLShaderError e) {
            error ("Error in thumbnail shader: %s", e.message);
        }

        framebuffer = new GLFramebuffer ();

        context_recreated = true;

        get_native ().get_surface ().notify["scale"].connect (queue_render);
    }

    public override void unrealize () {
        get_native ().get_surface ().notify["scale"].disconnect (queue_render);

        make_current ();

        if (unlikely (get_error () != null)) {
            base.unrealize ();
            return;
        }

        vertex_array = null;
        vertex_buffer = null;
        element_buffer = null;
        shader = null;
        platform_shader = null;
        texture = null;
        framebuffer = null;

        base.unrealize ();
    }

    public override bool render (Gdk.GLContext context) {
        var error = get_error ();
        if (unlikely (error != null))
            critical (error.message);

        glClearColor (0.0f, 0.0f, 0.0f, 0.0f);
        glClear (GL_COLOR_BUFFER_BIT);

        draw_frame ();

        glFlush ();

        return Gdk.EVENT_STOP;
    }

    private Hs.Border get_effective_overscan () {
        if (crop_overscan)
            return frame.overscan;

        return { 0, 0, 0, 0 };
    }

    private string? get_effective_filter (VideoFilterPlatform filter_platform) {
        var category = filter_platform.get_category ();

        string name;

        if (category == CONSOLE)
            name = settings.console_video_filter;
        else if (category == HANDHELD)
            name = settings.handheld_video_filter;
        else
            assert_not_reached ();

        return VideoFilterUtils.get_effective_filter (filter_platform, name);
    }

    private void draw_frame () {
        if (unlikely (frame == null || frame.texture == null))
            return;

        int scale = (int) Math.ceil (get_native ().get_surface ().scale);
        int widget_width = get_width () * scale;
        int widget_height = get_height () * scale;

        if (unlikely (context_recreated ||
                      frame.texture.width != framebuffer.width ||
                      frame.texture.height != framebuffer.height)) {
            framebuffer.bind ();
            framebuffer.create_texture (
                frame.texture.width, frame.texture.height, LINEAR, LINEAR, BORDER, RGBA8
            );
            GLFramebuffer.unbind ();

            attach_buffers ();
        }

        if (platform_filter_recreated || context_recreated)
            create_platform_filter ();

        if (frame_changed || context_recreated) {
            texture.bind ();
            texture.upload (frame.texture);
            GLTexture.unbind ();
        }

        var overscan = get_effective_overscan ();

        if (unlikely (frame_changed ||
                      screen_layout_changed ||
                      platform_filter_changed ||
                      context_recreated)) {
            framebuffer.bind (GL_DRAW_FRAMEBUFFER);

            glViewport (0, 0, framebuffer.width, framebuffer.height);

            glClearColor (0.0f, 0.0f, 0.0f, 0.0f);
            glClear (GL_COLOR_BUFFER_BIT);

            platform_shader.bind ();
            platform_shader.set_attribute_pointer ("position", 2, GL_FLOAT);
            platform_shader.set_attribute_pointer ("texCoord", 2, GL_FLOAT);

            texture.bind ();

            GLUtils.set_active_texture (0);
            texture.set_params (NEAREST, NEAREST, EDGE);
            platform_shader.set_uniform_int ("u_source", 0);

            Graphene.Vec2 source_size = {};
            source_size.init (texture.width, texture.height);
            platform_shader.set_uniform_vec2 ("u_sourceSize", source_size);

            platform_shader.set_uniform_bool (
                "u_swizzleRB", texture.get_need_rb_swizzle ()
            );

            var filter_platform = screen_set.get_filter_platform ();
            var category = filter_platform.get_category ();
            if (category == CONSOLE) {
                Graphene.Vec4 overscan_vec = {};
                overscan_vec.init (
                    overscan.left, overscan.top,
                    overscan.right, overscan.bottom
                );
                platform_shader.set_uniform_vec4 ("u_overscan", overscan_vec);

                platform_shader.set_uniform_bool ("u_correctColors", false);

                platform_shader.set_uniform_bool (
                    "u_grayscale", frame.colorburst.is_grayscale ()
                );
            } else /* HANDHELD */ {
                platform_shader.set_uniform_vec4 ("u_overscan", Graphene.Vec4.zero ());

                string filter_str = get_effective_filter (filter_platform) ?? "nearest";
                var filter = VideoFilterRegistry.get_instance ().get_filter (filter_str);

                bool filter_color_correction = filter != null && filter.handle_color_correction;

                // We want to always color-correct thumbnails when using LCD filter,
                // snce we don't have a filter here. For comparison, the actual game
                // view skips color correction here instead as the filter will do it
                platform_shader.set_uniform_bool (
                    "u_correctColors", color_correction || filter_color_correction
                );

                platform_shader.set_uniform_bool ("u_grayscale", false);
            }

            platform_shader.set_uniform_int ("u_overscanMode", (int) VideoFilterOverscanMode.CLAMP);

            for (int i = 0; i < screens.length; i++) {
                var screen = screens[i];

                Graphene.Point position = { screen.area.origin.x, screen.area.origin.y };
                Graphene.Vec2 size = {};
                size.init (screen.area.size.width, screen.area.size.height);

                var transform = new Gsk.Transform ();
                transform = transform.translate ({ -1, -1 });
                transform = transform.scale (2, 2);
                transform = transform.translate (position);
                transform = transform.scale (size.get_x (), size.get_y ());

                var mvp = transform.to_matrix ();

                platform_shader.set_uniform_vec2 ("u_screenPosition", position.to_vec2 ());
                platform_shader.set_uniform_vec2 ("u_screenSize", size);
                platform_shader.set_uniform_bool ("u_flipped", frame.flipped);
                platform_shader.set_uniform_matrix ("u_mvp", mvp);

                screen_set.setup_filter (platform_shader, screen.id);

                element_buffer.draw ();
            }

            GLTexture.unbind ();
            GLShader.unbind ();
            GLFramebuffer.unbind (GL_DRAW_FRAMEBUFFER);

            attach_buffers ();
        }

        glViewport (0, 0, widget_width, widget_height);

        var normalized_overscan = NormalizedOverscan (
            overscan, frame.texture.width, frame.texture.height
        );

        var layout_result = screen_layout.layout (
            { widget_width, widget_height, 0, 0, 0, 0, },
            (float) frame.aspect_ratio,
            normalized_overscan,
            screens
        );

        assert (screens.length == layout_result.length);

        shader.bind ();
        shader.set_attribute_pointer ("position", 2, GL_FLOAT);
        shader.set_attribute_pointer ("texCoord", 2, GL_FLOAT);

        framebuffer.bind_texture ();
        shader.set_uniform_int ("u_source", 0);

        for (int i = 0; i < screens.length; i++) {
            var screen = screens[i];
            var result = layout_result[i];

            if (!result.visible)
                continue;

            var transform = new Gsk.Transform ();
            transform = transform.translate ({ -1, 1 });
            transform = transform.scale (2, -2);
            transform = transform.scale (1.0f / widget_width, 1.0f / widget_height);

            transform = transform.translate ({ widget_width / 2.0f, widget_height / 2.0f });
            transform = transform.rotate (result.angle);
            transform = transform.translate ({ -widget_width / 2.0f, -widget_height / 2.0f });

            transform = transform.transform (result.transform);
            transform = transform.scale (result.width, result.height);

            Graphene.Rect rect = {{ 0, 0 }, { 1, 1 }};
            var transformed_rect = transform.transform_bounds (rect);

            if (!transformed_rect.intersection ({{ -1, -1 }, { 2, 2 }}, null))
                continue;

            var mvp = transform.to_matrix ();

            Graphene.Vec2 position = {}, size = {};
            position.init (screen.area.origin.x, screen.area.origin.y);
            size.init (screen.area.size.width, screen.area.size.height);

            shader.set_uniform_vec2 ("u_screenPosition", position);
            shader.set_uniform_vec2 ("u_screenSize", size);

            Graphene.Vec4 overscan_vec = {};
            overscan_vec.init (
                normalized_overscan.left,
                normalized_overscan.top,
                normalized_overscan.right,
                normalized_overscan.bottom
            );
            shader.set_uniform_vec4 ("u_overscan", overscan_vec);

            shader.set_uniform_matrix ("u_mvp", mvp);

            element_buffer.draw ();
        }

        GLTexture.unbind ();
        GLShader.unbind ();

        frame_changed = false;
        screen_layout_changed = false;
        platform_filter_changed = false;
        platform_filter_recreated = false;
        context_recreated = false;
    }

    private void create_platform_filter () {
        var shared = ResourceUtils.load_to_string (
            "/app/drey/Highscore/display/prepare.glsl"
        );

        var filenames = new GenericArray<string> ();
        filenames.add ("prepare.glsl");

        string main;

        try {
            var path = screen_set.get_filter_path ();
            var file = File.new_for_uri (@"resource://$path");

            main = GLUtils.preprocess_glsl (file, filenames);
        } catch (Error e) {
            error ("Failed to read platform shader: %s", e.message);
        }

        try {
            platform_shader = new GLShader (
                context, { shared, "\n", main }, filenames.data
            );
        } catch (GLShaderError e) {
            error ("Error in platform shader: %s", e.message);
        }
    }
}
