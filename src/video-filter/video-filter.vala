// This file is part of Highscore. License: GPL-3.0-or-later

using GL;

public enum Highscore.VideoFilterDimensionType {
    FILL,
    PERCENTAGE,
    ABSOLUTE,
    DEINTERLACING
}

public enum Highscore.VideoFilterOverscanMode {
    KEEP,
    BLANK,
    CLAMP;

    public static VideoFilterOverscanMode? from_string (string value) {
        if (value == "keep")
            return KEEP;

        if (value == "blank")
            return BLANK;

        if (value == "clamp")
            return CLAMP;

        return null;
    }
}

public class Highscore.VideoFilter : Object {
    private const int MAX_BLENDING_FRAMES = 1;

    public const string DEFAULT_VERTEX_SHADER = "void hs_main() {}";
    public const string DEFAULT_FRAGMENT_SHADER = """
        vec4 hs_main() {
            return texture(u_source, v_texCoord);
        }
    """;

    public VideoFilterDescription description { get; construct; }
    public VideoFilterPlatform platform { get; construct; }
    public DeinterlacingMode deinterlacing { get; construct; }
    public bool interframe_blending { get; construct; }

    public string name {
        get { return description.name; }
    }

    public int n_passes {
        get { return passes.length; }
    }

    public GLFilterMode filter_mode {
        get { return description.get_passes ()[0].filter_mode; }
    }

    public GLWrapMode wrap_mode {
        get { return description.get_passes ()[0].wrap_mode; }
    }

    public VideoFilterOverscanMode overscan_mode {
        get { return description.overscan_mode; }
    }

    public int blending_frames {
        get {
            int f;

            if (description.custom_deinterlacing)
                f = description.deinterlace_frames;
            else
                f = deinterlacing.get_frames ();

            for (int i = 0; i < f; i++) {
                if (i >= frames.length || frames[i].interlacing_mode == NONE) {
                    f = int.min (i - 1, 0);
                    break;
                }
            }

            int blend_frames = interframe_blending ? 1 : 0;

            return int.max (f, history_frames + blend_frames);
        }
    }

    public int history_frames {
        get {
            return description.history_frames;
        }
    }

    public bool handle_color_correction {
        get { return description.handle_color_correction; }
    }

    public bool handle_colorburst {
        get { return description.handle_colorburst; }
    }

    public bool handle_pointer {
        get { return description.handle_pointer; }
    }

    private class FrameData {
        public GLFramebuffer?[] screens;
        public Hs.InterlacingMode interlacing_mode;
        public Hs.Border overscan;
        public Colorburst colorburst;
        public Hs.Region region;
        public double audio_level;
    }

    private class ScreenData {
        public int viewport_width;
        public int viewport_height;
        public Graphene.Matrix mvp;
        public float angle;
        public float aspect_ratio;
        public double opacity;
        public double pointer_x;
        public double pointer_y;
    }

    private class PassScreenData {
        public GLFramebuffer framebuffer;
        public GLFramebuffer[] history;

        public int output_width;
        public int output_height;
    }

    private class PassData {
        public int phase;
        public int history_frames;

        public string vertex;
        public string fragment;

        public string[] filenames;

        public GLShader shader;

        public PassScreenData[] screens;

        public bool is_final;
    }

    private class TextureData {
        public Gdk.Texture gdk_texture;
        public GLTexture texture;
    }

    private HashTable<string, VideoFilterUniform>? setting_values;
    private FrameData[] frames;
    private ScreenData[] screens;
    private PassData[] passes;
    private TextureData[] textures;
    private int n_screens;
    private float scale;

    private bool crop_overscan;

    private bool realized;
    private int bound_textures;

    private bool blurred;

    public VideoFilter (
        VideoFilterDescription description,
        VideoFilterPlatform platform,
        DeinterlacingMode deinterlacing,
        bool interframe_blending
    ) {
        Object (
            description: description,
            platform: platform,
            deinterlacing: deinterlacing,
            interframe_blending: interframe_blending
        );
    }

    construct {
        frames = {};

        for (int i = 0; i < 1 + get_history_length (); i++) {
            var data = new FrameData ();

            data.screens = {};

            frames += data;
        }

        passes = {};

        bool before_deinterlacing = true;
        int pass = 0;

        foreach (var desc in description.get_passes ()) {
            var data = new PassData ();

            if (desc.deinterlacing)
                before_deinterlacing = false;

            var filenames = new GenericArray<string> ();

            filenames.add ("shared.glsl");

            if (desc.finalize) {
                var str = ResourceUtils.load_to_string (
                    "/app/drey/Highscore/video-filter/finalize.glsl"
                );
                data.vertex = str;
                data.fragment = str;

                filenames.add ("finalize.glsl");
                filenames.add ("finalize.glsl");
            } else if (desc.deinterlacing && description.deinterlace_frames == 0) {
                data.vertex = DEFAULT_VERTEX_SHADER;
                data.fragment = ResourceUtils.load_to_string (
                    "/app/drey/Highscore/video-filter/deinterlace.glsl"
                );

                filenames.add ("(default vertex)");
                filenames.add ("deinterlace.glsl");
            } else {
                if (desc.vertex != null) {
                    try {
                        var file = description.get_file (desc.vertex);

                        data.vertex = GLUtils.preprocess_glsl (file, filenames);
                    } catch (Error e) {
                        critical (
                            "Failed to read vertex shader %s: %s",
                            desc.vertex, e.message
                        );

                        data.vertex = DEFAULT_VERTEX_SHADER;
                        filenames.add ("(default vertex)");
                    }
                } else {
                    data.vertex = DEFAULT_VERTEX_SHADER;
                    filenames.add ("(default vertex)");
                }

                if (desc.fragment != null) {
                    try {
                        var file = description.get_file (desc.fragment);

                        data.fragment = GLUtils.preprocess_glsl (file, filenames);
                    } catch (Error e) {
                        critical (
                            "Failed to read fragment shader %s: %s",
                            desc.fragment, e.message
                        );

                        data.fragment = DEFAULT_FRAGMENT_SHADER;
                        filenames.add ("(default fragment)");
                    }
                } else {
                    data.fragment = DEFAULT_FRAGMENT_SHADER;
                    filenames.add ("(default fragment)");
                }
            }

            data.filenames = {};

            foreach (var filename in filenames)
                data.filenames += filename;

            data.history_frames = (before_deinterlacing || (pass == 0 && history_frames > 0)) ? blending_frames : 0;
            data.is_final = false;

            passes += data;
            data.screens = {};

            pass++;
        }

        textures = {};

        foreach (var desc in description.get_textures ()) {
            var data = new TextureData ();

            try {
                data.gdk_texture = description.read_texture (desc.path);
            } catch (Error e) {
                critical (
                    "Failed to load texture %s: %s",
                    desc.path, e.message
                );
            }

            textures += data;
        }

        passes[passes.length - 1].is_final = true;

        screens = {};
    }

    public void realize (Gdk.GLContext context) throws VideoFilterError {
        var shared = ResourceUtils.load_to_string (
            "/app/drey/Highscore/video-filter/shared.glsl"
        );

        for (int i = 0; i < textures.length; i++) {
            var data = textures[i];
            var desc = description.get_textures ()[i];

            var tex = data.gdk_texture;

            data.texture = new GLTexture ();

            data.texture.bind ();
            data.texture.upload (tex);
            data.texture.set_params (
                desc.filter_mode, desc.filter_mode, desc.wrap_mode
            );
            GLTexture.unbind ();
        }

        for (int i = 0; i < passes.length; i++) {
            var data = passes[i];

            string[] sources = {};

            var builder = new StringBuilder ();

            var pass_desc = description.get_passes ()[i];
            if (pass_desc.deinterlacing)
                builder.append ("#define DEINTERLACING\n");

            if (description.handle_blur)
                builder.append ("#define HANDLE_BLUR\n");

            if (description.handle_colorburst)
                builder.append ("#define HANDLE_COLORBURST\n");

            if (description.handle_pointer)
                builder.append ("#define HANDLE_POINTER\n");

            builder.append ("\n");

            for (int p = VideoFilterPlatform.UNKNOWN; p < VideoFilterPlatform.N_PLATFORMS; p++) {
                var platform = (VideoFilterPlatform) p;
                builder.append_printf (
                    "#define PLATFORM_%s %d\n", platform.get_macro_name (), p
                );
            }

            builder.append ("\n");

            builder.append_printf (
                "#define PLATFORM PLATFORM_%s\n\n", platform.get_macro_name ()
            );

            builder.append ("#line 1 0\n");
            builder.append (shared);

            builder.append ("\n\n");

            for (int j = 0; j < i; j++) {
                var nth_pass_desc = description.get_passes ()[j];

                if (nth_pass_desc.name != null) {
                    builder.append_printf (
                        "uniform sampler2D u_passOutput%s;\n", nth_pass_desc.name
                    );
                    builder.append_printf (
                        "uniform vec4 u_passOutput%sSize;\n", nth_pass_desc.name
                    );
                    builder.append ("\n");
                }
            }

            for (int j = 0; j < history_frames; j++) {
                builder.append_printf ("uniform sampler2D u_history%d;\n", j + 1);
                builder.append_printf ("uniform vec4 u_history%dSize;\n", j + 1);
                builder.append ("\n");
            }

            foreach (var desc in description.get_textures ()) {
                builder.append_printf ("uniform sampler2D u_texture%s;\n", desc.name);
                builder.append_printf ("uniform vec4 u_texture%sSize;\n", desc.name);
                builder.append ("\n");
            }

            if (pass_desc.deinterlacing) {
                if (description.deinterlace_frames == 0) {
                    builder.append_printf ("#define DEINTERLACING_MODE %d\n", (int) deinterlacing);
                    builder.append ("\n");
                }

                for (int j = 0; j < int.max (blending_frames, MAX_BLENDING_FRAMES); j++) {
                    builder.append_printf ("uniform sampler2D u_source%d;\n", j + 1);
                    builder.append_printf ("uniform vec4 u_source%dSize;\n", j + 1);
                    builder.append ("\n");
                }
            }

            if (description.get_macros () != null) {
                foreach (var macro in description.get_macros ())
                    builder.append_printf ("#define %s %s\n", macro.name, macro.value);

                builder.append ("\n");
            }

            if (pass_desc.macros != null) {
                foreach (var macro in pass_desc.macros)
                    builder.append_printf ("#define %s %s\n", macro.name, macro.value);

                builder.append ("\n");
            }

            sources += builder.free_and_steal ();

            sources += "#ifdef VERTEX\n\n";
            sources += data.vertex;
            sources += "\n\n#else // FRAGMENT\n\n";
            sources += data.fragment;
            sources += "\n\n#endif // FRAGMENT";

            try {
                data.shader = new GLShader (context, sources, data.filenames);
            } catch (GLShaderError e) {
                throw new VideoFilterError.COMPILE_FAILURE (
                    "Error in %s filter: %s", description.name, e.message
                );
            }
        }

        realized = true;
    }

    public void unrealize () {
        screens = {};

        foreach (var pass in passes) {
            pass.shader = null;
            pass.screens = {};
        }

        foreach (var frame in frames)
            frame.screens = {};

        screens = {};
        n_screens = 0;

        realized = false;
    }

    private void set_n_screens (int n) {
        if (n_screens == n)
            return;

        n_screens = n;

        if (n_screens > screens.length) {
            for (int i = screens.length; i < n_screens; i++) {
                screens += new ScreenData ();

                foreach (var frame in frames)
                    frame.screens += null;

                foreach (var pass in passes) {
                    var data = new PassScreenData ();

                    data.framebuffer = new GLFramebuffer ();
                    data.history = {};

                    data.framebuffer.set_data<bool> ("invalidated", true);

                    for (int j = 0; j < pass.history_frames; j++) {
                        var fb = new GLFramebuffer ();

                        fb.set_data<bool> ("invalidated", true);

                        data.history += fb;
                    }

                    pass.screens += data;
                }
            }
        } else if (n_screens < screens.length) {
            screens = screens[:n_screens];

            foreach (var frame in frames)
                frame.screens = frame.screens[:n_screens];

            foreach (var pass in passes)
                pass.screens = pass.screens[:n_screens];
        }
    }

    public struct ScreenSpec {
        int width;
        int height;
        int viewport_width;
        int viewport_height;
        float aspect_ratio;
        Graphene.Matrix mvp;
        float angle;
        double opacity;
        double pointer_x;
        double pointer_y;
    }

    public void set_screens (
        ScreenSpec[] screen_specs,
        Hs.InterlacingMode interlacing,
        float scale
    ) requires (realized) {
        set_n_screens (screen_specs.length);

        for (int i = 0; i < screens.length; i++) {
            float width = screen_specs[i].width;
            float height = screen_specs[i].height;

            screens[i].viewport_width = screen_specs[i].viewport_width;
            screens[i].viewport_height = screen_specs[i].viewport_height;
            screens[i].mvp = screen_specs[i].mvp;
            screens[i].angle = (float) (screen_specs[i].angle * Math.PI / 180.0);
            screens[i].aspect_ratio = (float) screen_specs[i].aspect_ratio;
            screens[i].opacity = screen_specs[i].opacity;
            screens[i].pointer_x = screen_specs[i].pointer_x;
            screens[i].pointer_y = screen_specs[i].pointer_y;

            this.scale = scale;

            for (int j = 0; j < passes.length; j++) {
                var desc = description.get_passes ()[j];
                var data = passes[j];
                var screen = data.screens[i];

                switch (desc.width_type) {
                    case FILL:
                        width = screen_specs[i].viewport_width;
                        break;
                    case PERCENTAGE:
                        width *= desc.width;
                        break;
                    case ABSOLUTE:
                        width = desc.width;
                        break;
                    case DEINTERLACING:
                        // This type can only be used for height
                        assert_not_reached ();
                }

                if (desc.min_width >= 0)
                    width = float.max (width, desc.min_width);
                if (desc.max_width >= 0)
                    width = float.min (width, desc.max_width);

                switch (desc.height_type) {
                    case FILL:
                        height = screen_specs[i].viewport_height;
                        break;
                    case PERCENTAGE:
                        height *= desc.height;
                        break;
                    case ABSOLUTE:
                        height = desc.height;
                        break;
                    case DEINTERLACING:
                        if (interlacing != NONE)
                            height *= deinterlacing.get_height ();
                        break;
                }

                if (desc.min_height >= 0)
                    height = float.max (height, desc.min_height);
                if (desc.max_height >= 0)
                    height = float.min (height, desc.max_height);

                int prev_output_width = screen.output_width;
                int prev_output_height = screen.output_height;

                screen.output_width = (int) Math.ceil (width);
                screen.output_height = (int) Math.ceil (height);

                if (screen.output_width != prev_output_width ||
                    screen.output_height != prev_output_height) {
                    GLFilterMode filter_mode;
                    GLWrapMode wrap_mode;

                    if (!data.is_final) {
                        var next_desc = description.get_passes ()[j + 1];

                        filter_mode = next_desc.filter_mode;
                        wrap_mode = next_desc.wrap_mode;
                    } else {
                        filter_mode = NEAREST;
                        wrap_mode = BORDER;
                    }

                    screen.framebuffer.bind ();
                    screen.framebuffer.create_texture (
                        screen.output_width, screen.output_height,
                        filter_mode, filter_mode, wrap_mode, desc.format
                    );

                    screen.framebuffer.set_data<bool> ("invalidated", true);

                    for (int k = 0; k < screen.history.length; k++) {
                        screen.history[k].bind ();
                        screen.history[k].create_texture (
                            screen.output_width, screen.output_height,
                            filter_mode, filter_mode, wrap_mode, desc.format
                        );

                        glClearColor (0.0f, 0.0f, 0.0f, 1.0f);
                        glClear (GL_COLOR_BUFFER_BIT);

                        screen.history[k].set_data<bool> ("invalidated", true);
                    }

                    GLFramebuffer.unbind ();
                }
            }
        }
    }

    public void bind (int pass) requires (realized) {
        var data = passes[pass];

        data.shader.bind ();
        data.shader.set_attribute_pointer ("position", 2, GL_FLOAT);
        data.shader.set_attribute_pointer ("texCoord", 2, GL_FLOAT);
    }

    public void unbind (int pass) requires (realized) {
        GLShader.unbind ();
    }

    private inline void bind_fb_texture (GLShader shader, int tex, string name, GLFramebuffer framebuffer) {
        GLUtils.set_active_texture (tex);
        framebuffer.bind_texture ();
        shader.set_uniform_int (name, tex);

        int width = framebuffer.width;
        int height = framebuffer.height;

        Graphene.Vec4 size = {};
        size.init (width, height, 1.0f / width, 1.0f / height);
        shader.set_uniform_vec4 (@"$(name)Size", size);
    }

    private inline void bind_texture (GLShader shader, int tex, string name, GLTexture texture) {
        GLUtils.set_active_texture (tex);
        texture.bind ();
        shader.set_uniform_int (name, tex);

        int width = texture.width;
        int height = texture.height;

        Graphene.Vec4 size = {};
        size.init (width, height, 1.0f / width, 1.0f / height);
        shader.set_uniform_vec4 (@"$(name)Size", size);
    }

    private unowned FrameData get_frame (int frame, int screen) {
        frame = int.min (frame, frames.length - 1);

        for (int i = frame; i >= 0; i--) {
            if (frames[i].screens[screen] != null) {
                frame = i;
                break;
            }
        }

        return frames[frame];
    }

    private unowned GLFramebuffer get_pass_output (int pass, int frame, int screen) requires (pass >= -1) {
        if (pass < 0)
            return get_frame (frame, screen).screens[screen];

        unowned var pass_data = passes[pass];
        unowned var pass_screen_data = pass_data.screens[screen];

        if (frame == 0)
            return pass_screen_data.framebuffer;

        frame = int.min (frame, pass_screen_data.history.length);

        return pass_screen_data.history[frame - 1];
    }

    public void start_render (int frame, int pass, int screen) requires (realized) {
        unowned var screen_data = screens[screen];
        unowned var desc = description.get_passes ()[pass];
        unowned var pass_data = passes[pass];
        unowned var pass_screen_data = pass_data.screens[screen];
        unowned var shader = pass_data.shader;

        assert (frame <= pass_data.history_frames);

        var frame_data = get_frame (frame, screen);

        int next_texture = 0;
        int original_pass = -1;

        if (description.get_passes ()[0].deinterlacing &&
            description.deinterlace_frames == 0 &&
            pass > 0 &&
            !desc.finalize) {
            // Special case for when deinterlacing is done as the first pass:
            // treat output of the implicit pass as the original value
            original_pass = 0;
        }

        var orig = get_pass_output (original_pass, frame, screen);

        bind_fb_texture (shader, next_texture, "u_original", orig);

        if (pass > 0) {
            unowned var prev_pass_desc = description.get_passes ()[pass - 1];
            var framebuffer = get_pass_output (pass - 1, frame, screen);

            bind_fb_texture (shader, ++next_texture, "u_source", framebuffer);

            if (prev_pass_desc.name != null) {
                bind_fb_texture (
                    shader, next_texture, @"u_passOutput$(prev_pass_desc.name)",
                    framebuffer
                );
            }

            for (int i = 0; i < pass - 1; i++) {
                unowned var nth_pass_desc = description.get_passes ()[i];

                if (nth_pass_desc.name != null) {
                    bind_fb_texture (
                        shader, ++next_texture, @"u_passOutput$(nth_pass_desc.name)",
                        get_pass_output (i, frame, screen)
                    );
                }
            }
        } else {
           bind_fb_texture (shader, next_texture, "u_source", orig);
        }

        for (int j = 0; j < history_frames; j++) {
            bind_fb_texture (
                shader, ++next_texture, @"u_history$(j + 1)",
                get_pass_output (original_pass, frame + j + 1, screen)
            );
        }

        for (int i = 0; i < textures.length; i++) {
            unowned var texture_data = textures[i];
            unowned var texture_desc = description.get_textures ()[i];

            bind_texture (
                shader,
                ++next_texture,
                @"u_texture$(texture_desc.name)",
                texture_data.texture
            );
        }

        Graphene.Matrix mvp = {};

        if (desc.finalize) {
            mvp = screen_data.mvp;

            shader.set_uniform_float ("u_opacity", (float) screen_data.opacity);
            shader.set_uniform_int ("u_overscanMode", description.overscan_mode);
        } else {
            get_pass_output (pass, frame, screen).bind (GL_DRAW_FRAMEBUFFER);
            glViewport (0, 0, pass_screen_data.output_width, pass_screen_data.output_height);

            mvp.init_identity ();
            mvp.scale (2, 2, 1);
            mvp.translate ({ -1, -1, 0 });
        }

        shader.set_uniform_matrix ("u_mvp", mvp);

        Graphene.Vec4 size = {};

        size.init (
            pass_screen_data.output_width,
            pass_screen_data.output_height,
            1.0f / pass_screen_data.output_width,
            1.0f / pass_screen_data.output_height
        );
        shader.set_uniform_vec4 ("u_outputSize", size);

        size.init (
            screen_data.viewport_width,
            screen_data.viewport_height,
            1.0f / screen_data.viewport_width,
            1.0f / screen_data.viewport_height
        );
        shader.set_uniform_vec4 ("u_viewportSize", size);
        shader.set_uniform_float ("u_scaleFactor", scale);

        shader.set_uniform_int ("u_phase", pass_data.phase);

        shader.set_uniform_float ("u_aspectRatio", screen_data.aspect_ratio);
        shader.set_uniform_float ("u_rotationAngle", screen_data.angle);

        Graphene.Vec4 overscan_vec = {};
        overscan_vec.init (
            frame_data.overscan.left, frame_data.overscan.top,
            frame_data.overscan.right, frame_data.overscan.bottom
        );
        shader.set_uniform_vec4 ("u_overscan", overscan_vec);
        shader.set_uniform_bool ("u_cropOverscan", crop_overscan);

        Graphene.Vec3 colorburst_vec = {};
        colorburst_vec.init (
            (float) frame_data.colorburst.cycle_length,
            (float) frame_data.colorburst.line_offset,
            (float) frame_data.colorburst.field_offset
        );
        shader.set_uniform_vec3 ("u_colorburst", colorburst_vec);

        switch (frame_data.interlacing_mode) {
            case NONE:
                shader.set_uniform_bool ("u_interlaced", false);
                shader.set_uniform_int ("u_field", 0);
                break;
            case ODD_FIELD:
                shader.set_uniform_bool ("u_interlaced", true);
                shader.set_uniform_int ("u_field", 0);
                break;
            case EVEN_FIELD:
                shader.set_uniform_bool ("u_interlaced", true);
                shader.set_uniform_int ("u_field", 1);
                break;
            default:
                assert_not_reached ();
        }

        shader.set_uniform_int ("u_region", frame_data.region);

        shader.set_uniform_float ("u_audioLevel", (float) frame_data.audio_level);

        if (description.handle_blur)
            shader.set_uniform_bool ("u_blurred", blurred);

        if (description.handle_pointer) {
            Graphene.Vec2 pointer_vec = {};
            pointer_vec.init (
                (float)screen_data.pointer_x, (float) screen_data.pointer_y
            );

            shader.set_uniform_vec2 ("u_pointerPosition", pointer_vec);
        }

        unowned var settings = description.get_settings ();
        foreach (unowned var setting in settings) {
            if (setting_values != null && setting.uniform in setting_values) {
                unowned var uniform = setting_values[setting.uniform];
                uniform.apply (shader);
                continue;
            }

            var uniform = description.get_setting (setting.uniform).get_default ();
            uniform.apply (shader);
        }

        if (desc.deinterlacing) {
            for (int j = 0; j < blending_frames; j++) {
                var fb = get_pass_output (pass - 1, frame + j + 1, screen);

                bind_fb_texture (shader, ++next_texture, @"u_source$(j + 1)", fb);
            }

            shader.set_uniform_bool ("u_blendFrames", interframe_blending);
        }

        bound_textures = next_texture + 1;
    }

    public void end_render (int frame, int pass, int screen) requires (realized) {
        for (int i = 0; i < bound_textures; i++) {
            GLUtils.set_active_texture (i);
            GLTexture.unbind ();
        }

        GLUtils.set_active_texture (0);
        GLFramebuffer.unbind (GL_DRAW_FRAMEBUFFER);

        var fb = get_pass_output (pass, frame, screen);
        fb.set_data<bool> ("invalidated", false);

        bound_textures = 0;
    }

    public void start_frame (int frames_elapsed, bool blurred) requires (realized) {
        blurred &= description.handle_blur;

        if (frames_elapsed == 0 && blurred == this.blurred)
            return;

        this.blurred = blurred;

        for (int i = 0; i < passes.length; i++) {
            unowned var data = passes[i];

            for (int j = 0; j < data.screens.length; j++) {
                unowned var screen = data.screens[j];

                // No history, just invalidate the screen
                if (data.history_frames == 0) {
                    screen.framebuffer.set_data<bool> ("invalidated", true);
                    continue;
                }

                // Too many frames elapsed, just invalidate them all
                if (frames_elapsed < 0 || frames_elapsed > screen.history.length) {
                    screen.framebuffer.set_data<bool> ("invalidated", true);

                    foreach (unowned var fb in screen.history)
                        fb.set_data<bool> ("invalidated", true);

                    continue;
                }

                // Cycle framebuffers
                for (int f = 0; f < frames_elapsed; f++) {
                    var tmp = screen.history[screen.history.length - 1];

                    for (int k = screen.history.length - 1; k > 0; k--)
                        screen.history[k] = screen.history[k - 1];

                    screen.history[0] = screen.framebuffer;

                    screen.framebuffer = tmp;

                    screen.framebuffer.set_data<bool> ("invalidated", true);
                }
            }
        }
    }

    public void end_frame (int frames_elapsed) requires (realized) {
        if (frames_elapsed <= 0)
            return;

        for (int i = 0; i < passes.length; i++) {
            unowned var desc = description.get_passes ()[i];
            unowned var data = passes[i];

            data.phase = (data.phase + (int) frames_elapsed) % desc.modulo;
        }
    }

    public void set_metadata (bool crop_overscan) {
        this.crop_overscan = crop_overscan;
    }

    public void set_frame_data (
        int frame,
        GLFramebuffer[] framebuffers,
        Frame metadata
    ) requires (realized) {
        unowned var data = frames[frame];

        data.screens = framebuffers;

        data.interlacing_mode = metadata.interlacing;
        data.overscan = metadata.overscan;
        data.colorburst = metadata.colorburst;
        data.region = metadata.region;
        data.audio_level = metadata.audio_level;
    }

    public void clear_frame_data (int frame) {
        unowned var data = frames[frame];

        for (int i = 0; i < data.screens.length; i++)
            data.screens[i] = null;
    }

    public int get_pass_history_length (int pass) {
        return passes[pass].history_frames;
    }

    public bool get_frame_invalidated (int frame, int pass, int screen) {
        var pass_desc = description.get_passes ()[pass];
        if (pass_desc.finalize)
            return true;

        unowned var pass_data = passes[pass];
        unowned var pass_screen_data = pass_data.screens[screen];
        GLFramebuffer fb;

        if (frame > 0)
            fb = pass_screen_data.history[frame - 1];
        else
            fb = pass_screen_data.framebuffer;

        return fb.get_data<bool> ("invalidated");
    }

    public GLFramebuffer get_output (int screen) {
        return passes[passes.length - 1].screens[screen].framebuffer;
    }

    public int get_viewport_width (int screen) {
        return screens[screen].viewport_width;
    }

    public int get_viewport_height (int screen) {
        return screens[screen].viewport_height;
    }

    public VideoFilterUniform? get_setting (string name) {
        if (setting_values == null)
            return null;

        return setting_values[name];
    }

    public int get_history_length () {
        return blending_frames;
    }

    public void apply_settings (Variant values) {
        if (setting_values == null)
            setting_values = new HashTable<string, VideoFilterUniform> (str_hash, str_equal);
        else
            setting_values.remove_all ();

        var iter = values.iterator ();
        string? key = null;
        Variant? val = null;

        while (iter.next ("{sv}", out key, out val)) {
            unowned var setting = description.get_setting (key);
            if (setting == null)
                continue;

            VideoFilterUniform uniform;

            switch (setting.setting_type) {
                case BOOL:
                    uniform = new VideoFilterUniform.bool (setting.uniform, val.get_boolean ());
                    break;
                case FLOAT:
                    uniform = new VideoFilterUniform.float (setting.uniform, (float) val.get_double ());
                    break;
                case INT:
                    uniform = new VideoFilterUniform.int (setting.uniform, val.get_int32 ());
                    break;
                case ENUM:
                    var enum_setting = setting as VideoFilterSettingEnum;
                    int index = enum_setting.find_value_index (val.get_string ());
                    if (index < 0)
                        index = enum_setting.default_value;
                    uniform = new VideoFilterUniform.int (setting.uniform, index);
                    break;
                default:
                    assert_not_reached ();
            }

            set_setting (uniform);
        }

        invalidate_all ();
    }

    public void set_setting (VideoFilterUniform uniform) {
        if (setting_values == null)
            setting_values = new HashTable<string, VideoFilterUniform> (str_hash, str_equal);

        var name = uniform.get_name ();
        unowned var setting = description.get_setting (name);
        if (setting == null) {
            critical ("Nonexistent setting: %s", name);
            return;
        }

        if (setting.setting_type.get_uniform_type () != uniform.get_value_type ()) {
            critical ("Mismatched uniform type");
            return;
        }

        setting_values[name] = uniform;

        invalidate_all ();
    }

    public void reset_setting (string name) {
        if (setting_values == null)
            return;

        if (name in setting_values)
            setting_values.remove (name);

        if (setting_values.size () == 0)
            setting_values = null;

        invalidate_all ();
    }

    public void reset_settings () {
        if (setting_values == null)
            return;

        setting_values.remove_all ();
        setting_values = null;

        invalidate_all ();
    }

    public void invalidate_all () {
        foreach (unowned var pass in passes) {
            foreach (unowned var screen in pass.screens) {
                screen.framebuffer.set_data<bool> ("invalidated", true);

                foreach (unowned var fb in screen.history)
                    fb.set_data<bool> ("invalidated", true);
            }
        }
    }
}
