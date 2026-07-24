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

    public const string DEFAULT_VERTEX_SHADER = """
        void hs_main() {}
    """;

    public const string DEFAULT_FRAGMENT_SHADER = """
        vec4 hs_main() {
            return texture(u_source, v_texCoord);
        }
    """;

    public VideoFilterDescription description { get; construct; }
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
        get { return interframe_blending ? 1 : 0; }
    }

    public int history_frames {
        get {
            return description.history_frames;
        }
    }

    public bool color_correction {
        get { return description.color_correction; }
    }

    public bool grayscale {
        get { return description.grayscale; }
    }

    private class FrameData {
        public FrameScreenData[] screens;
        public Hs.InterlacingMode interlacing_mode;
        public Hs.Border overscan;
        public Colorburst colorburst;
        public VideoFilterPlatform platform;
        public Hs.Region region;
        public double volume;
    }

    private class FrameScreenData {
        public GLFramebuffer framebuffer;
        public float aspect_ratio;
    }

    private class ScreenData {
        public int viewport_width;
        public int viewport_height;
        public float angle;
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

    public VideoFilter (
        VideoFilterDescription description,
        DeinterlacingMode deinterlacing,
        bool interframe_blending
    ) {
        Object (
            description: description,
            deinterlacing: deinterlacing,
            interframe_blending: interframe_blending
        );
    }

    construct {
        frames = {};

        // +1 for current frame and 1 for feedback
        for (int i = 0; i < 1 + get_history_length (); i++) {
            var data = new FrameData ();

            data.screens = {};

            frames += data;
        }

        passes = {};

        bool before_deinterlacing = true;

        foreach (var desc in description.get_passes ()) {
            var data = new PassData ();

            if (desc.deinterlacing) {
                data.vertex = DEFAULT_VERTEX_SHADER;
                data.fragment = ResourceUtils.load_to_string (
                    "/app/drey/Highscore/video-filter/deinterlace.glsl"
                );
                data.history_frames = 1 + blending_frames;
                before_deinterlacing = false;
            } else {
                if (desc.vertex != null) {
                    try {
                        var file = description.get_file (desc.vertex);

                        data.vertex = GLUtils.preprocess_glsl (file);
                    } catch (Error e) {
                        critical (
                            "Failed to read vertex shader %s: %s",
                            desc.vertex, e.message
                        );

                        data.vertex = DEFAULT_VERTEX_SHADER;
                    }
                } else {
                    data.vertex = DEFAULT_VERTEX_SHADER;
                }

                if (desc.fragment != null) {
                    try {
                        var file = description.get_file (desc.fragment);

                        data.fragment = GLUtils.preprocess_glsl (file);
                    } catch (Error e) {
                        critical (
                            "Failed to read fragment shader %s: %s",
                            desc.fragment, e.message
                        );

                        data.fragment = DEFAULT_FRAGMENT_SHADER;
                    }
                } else {
                    data.fragment = DEFAULT_FRAGMENT_SHADER;
                }

                // We need 1 extra frame for feedback
                if (before_deinterlacing)
                    data.history_frames = blending_frames + 1;
                else
                    data.history_frames = 1;
            }

            data.is_final = false;

            passes += data;
            data.screens = {};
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
            data.texture.unbind ();
        }

        for (int i = 0; i < passes.length; i++) {
            var data = passes[i];

            var builder = new StringBuilder ();

            builder.append (shared);

            builder.append ("\n\n");

            for (int j = 0; j < i; j++) {
                var pass_desc = description.get_passes ()[j];

                if (pass_desc.name != null) {
                    builder.append_printf (
                        "uniform sampler2D u_passOutput%s;\n", pass_desc.name
                    );
                    builder.append_printf (
                        "uniform vec4 u_passOutput%sSize;\n", pass_desc.name
                    );
                    builder.append ("\n");
                }
            }

            for (int j = 0; j < passes.length; j++) {
                var pass_desc = description.get_passes ()[j];

                if (pass_desc.name != null) {
                    builder.append_printf (
                        "uniform sampler2D u_passFeedback%s;\n", pass_desc.name
                    );
                    builder.append_printf (
                        "uniform vec4 u_passFeedback%sSize;\n", pass_desc.name
                    );
                    builder.append ("\n");
                }
            }

            bool is_deinterlacing = description.get_passes ()[i].deinterlacing;
            int n_history_frames = is_deinterlacing ? MAX_BLENDING_FRAMES : history_frames;

            for (int j = 0; j < n_history_frames; j++) {
                builder.append_printf ("uniform sampler2D u_history%d;\n", j + 1);
                builder.append_printf ("uniform vec4 u_history%dSize;\n", j + 1);
                builder.append ("\n");
            }

            foreach (var desc in description.get_textures ()) {
                builder.append_printf ("uniform sampler2D u_texture%s;\n", desc.name);
                builder.append_printf ("uniform vec4 u_texture%sSize;\n", desc.name);
                builder.append ("\n");
            }

            builder.append ("#ifdef VERTEX");
            builder.append ("\n\n");

            builder.append (data.vertex);

            builder.append ("\n\n");
            builder.append ("#else // FRAGMENT");
            builder.append ("\n\n");

            builder.append (data.fragment);

            builder.append ("\n\n");
            builder.append ("#endif");

            try {
                data.shader = new GLShader (context, builder.free_and_steal ());
            } catch (GLShaderError e) {
                throw new VideoFilterError.COMPILE_FAILURE (
                    "Error in %s filter: %s", description.name, e.message
                );
            }
        }

        realized = true;
    }

    public void unrealize () {
        for (int i = 0; i < passes.length; i++) {
            var data = passes[i];

            data.shader = null;
            data.screens = {};
        }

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
                    frame.screens += new FrameScreenData ();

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

    public struct ScreenSize {
        int width;
        int height;
        int viewport_width;
        int viewport_height;
        float aspect_ratio;
        float angle;
    }

    public void resize (
        ScreenSize[] screen_sizes,
        Hs.InterlacingMode interlacing,
        float scale
    ) requires (realized) {
        set_n_screens (screen_sizes.length);

        for (int i = 0; i < screens.length; i++) {
            float width = screen_sizes[i].width;
            float height = screen_sizes[i].height;

            screens[i].viewport_width = screen_sizes[i].viewport_width;
            screens[i].viewport_height = screen_sizes[i].viewport_height;
            screens[i].angle = (float) (screen_sizes[i].angle * Math.PI / 180.0);

            frames[0].screens[i].aspect_ratio = (float) screen_sizes[i].aspect_ratio;

            this.scale = scale;

            for (int j = 0; j < passes.length; j++) {
                var desc = description.get_passes ()[j];
                var data = passes[j];
                var screen = data.screens[i];

                switch (desc.width_type) {
                    case FILL:
                        width = screen_sizes[i].viewport_width;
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
                        height = screen_sizes[i].viewport_height;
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
                    screen.framebuffer.unbind ();

                    screen.framebuffer.set_data<bool> ("invalidated", true);

                    for (int k = 0; k < screen.history.length; k++) {
                        screen.history[k].bind ();
                        screen.history[k].create_texture (
                            screen.output_width, screen.output_height,
                            filter_mode, filter_mode, wrap_mode, desc.format
                        );

                        glClearColor (0.0f, 0.0f, 0.0f, 1.0f);
                        glClear (GL_COLOR_BUFFER_BIT);

                        screen.history[k].unbind ();

                        screen.history[k].set_data<bool> ("invalidated", true);
                    }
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
        var data = passes[pass];

        data.shader.unbind ();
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

    private inline void unbind_fb_texture (int tex, GLFramebuffer framebuffer) {
        GLUtils.set_active_texture (tex);
        framebuffer.unbind_texture ();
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

    private inline void unbind_texture (int tex, GLTexture texture) {
        GLUtils.set_active_texture (tex);
        texture.unbind ();
    }

    public void start_render (int frame, int pass, int screen) requires (realized) {
        var screen_data = screens[screen];
        var frame_data = frames[frame];
        var frame_screen_data = frame_data.screens[screen];
        var desc = description.get_passes ()[pass];
        var pass_data = passes[pass];
        var pass_screen_data = pass_data.screens[screen];
        var shader = pass_data.shader;

        // frame 0 is the current frame and the last frame is for feedback only
        // so 1 + history_frames - 1 in practice
        assert (frame <= pass_data.history_frames);

        for (int i = frame; i >= 0; i--) {
            if (frames[i].screens[screen].framebuffer != null) {
                frame_data = frames[i];
                frame_screen_data = frame_data.screens[screen];
                break;
            }
        }

        int next_texture = 0;
        GLFramebuffer orig;

        if (description.get_passes ()[0].deinterlacing && pass > 0) {
            // Special case for when deinterlacing is done as the first pass:
            // treat output of the implicit pass as the original value
            if (frame == 0)
                orig = passes[0].screens[screen].framebuffer;
            else
                orig = passes[0].screens[screen].history[frame - 1];
        } else {
            orig = frame_screen_data.framebuffer;
        }

        bind_fb_texture (shader, next_texture, "u_original", orig);

        if (pass > 0) {
            var prev_pass_data = passes[pass - 1];
            var prev_pass_desc = description.get_passes ()[pass - 1];
            var prev_pass_screen_data = prev_pass_data.screens[screen];
            GLFramebuffer framebuffer;

            if (frame > 0)
                framebuffer = prev_pass_screen_data.history[frame - 1];
            else
                framebuffer = prev_pass_screen_data.framebuffer;

            bind_fb_texture (shader, ++next_texture, "u_source", framebuffer);

            if (prev_pass_desc.name != null) {
                bind_fb_texture (
                    shader, next_texture, @"u_passOutput$(prev_pass_desc.name)",
                    framebuffer
                );
            }

            for (int i = 0; i < pass - 1; i++) {
                var nth_pass_data = passes[i];
                var nth_pass_desc = description.get_passes ()[i];
                var nth_pass_screen_data = nth_pass_data.screens[screen];

                if (nth_pass_desc.name != null) {
                    if (frame > 0)
                        framebuffer = nth_pass_screen_data.history[frame - 1];
                    else
                        framebuffer = nth_pass_screen_data.framebuffer;

                    bind_fb_texture (
                        shader, ++next_texture, @"u_passOutput$(nth_pass_desc.name)",
                        framebuffer
                    );
                }
            }

            for (int i = 0; i < passes.length; i++) {
                var nth_pass_data = passes[i];
                var nth_pass_desc = description.get_passes ()[i];
                var nth_pass_screen_data = nth_pass_data.screens[screen];

                if (nth_pass_desc.name != null) {
                    bind_fb_texture (
                        shader, ++next_texture, @"u_passFeedback$(nth_pass_desc.name)",
                        nth_pass_screen_data.history[frame]
                    );
                }
            }
        } else {
            bind_fb_texture (shader, next_texture, "u_source", orig);
        }

        if (desc.deinterlacing && pass > 0) {
            for (int j = 0; j < blending_frames; j++) {
                var fb = passes[pass - 1].screens[screen].history[frame + j];
                bind_fb_texture (shader, ++next_texture, @"u_history$(j + 1)", fb);
            }
        } else {
            int n_frames = desc.deinterlacing ? blending_frames : history_frames;

            int max_frame = 0;
            for (int j = 0; j < n_frames + 1; j++) {
                if (frames[frame + j].screens[screen].framebuffer == null)
                    break;

                max_frame = frame + j;
            }

            for (int j = 0; j < n_frames; j++) {
                // frames[frame] is the current frame, so we start from 1
                int index = int.min (frame + j + 1, max_frame);

                bind_fb_texture (
                    shader, ++next_texture, @"u_history$(j + 1)",
                    frames[index].screens[screen].framebuffer
                );
            }
        }

        for (int i = 0; i < textures.length; i++) {
            var texture_data = textures[i];
            var texture_desc = description.get_textures ()[i];

            bind_texture (
                shader,
                ++next_texture,
                @"u_texture$(texture_desc.name)",
                texture_data.texture
            );
        }

        if (frame > 0)
            pass_screen_data.history[frame - 1].bind (GL_DRAW_FRAMEBUFFER);
        else
            pass_screen_data.framebuffer.bind (GL_DRAW_FRAMEBUFFER);

        glViewport (0, 0, pass_screen_data.output_width, pass_screen_data.output_height);

        Graphene.Matrix mvp = {};
        mvp.init_identity ();
        mvp.scale (2, 2, 1);
        mvp.translate ({ -1, -1, 0 });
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

        shader.set_uniform_float ("u_aspectRatio", frame_screen_data.aspect_ratio);
        shader.set_uniform_float ("u_rotationAngle", screen_data.angle);

        switch (frame_data.interlacing_mode) {
            case NONE:
                shader.set_uniform_bool ("u_interlaced", false);
                shader.set_uniform_int ("u_dominantField", 0);
                break;
            case ODD_FIELD:
                shader.set_uniform_bool ("u_interlaced", true);
                shader.set_uniform_int ("u_dominantField", 0);
                break;
            case EVEN_FIELD:
                shader.set_uniform_bool ("u_interlaced", true);
                shader.set_uniform_int ("u_dominantField", 1);
                break;
            default:
                assert_not_reached ();
        }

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
            (float) frame_data.colorburst.frame_offset
        );
        shader.set_uniform_vec3 ("u_colorburst", colorburst_vec);

        shader.set_uniform_int ("u_platform", frame_data.platform);
        shader.set_uniform_int ("u_region", frame_data.region);

        shader.set_uniform_float ("u_volume", (float) frame_data.volume);

        var uniforms = description.get_uniforms ();
        if (uniforms != null) {
            foreach (unowned var uniform in uniforms)
                uniform.apply (shader);
        }

        var settings = description.get_settings ();
        foreach (unowned var setting in settings) {
            if (setting_values != null && setting.uniform in setting_values) {
                unowned var uniform = setting_values[setting.uniform];
                uniform.apply (shader);
                continue;
            }

            var uniform = description.get_setting (setting.uniform).get_default ();
            uniform.apply (shader);
        }

        if (desc.uniforms != null) {
            foreach (unowned var uniform in desc.uniforms)
                uniform.apply (shader);
        }

        if (desc.deinterlacing) {
            shader.set_uniform_int ("u_deinterlacingMode", (int) deinterlacing);
            shader.set_uniform_bool ("u_blendFrames", interframe_blending);
        }
    }

    public void end_render (int frame, int pass, int screen) requires (realized) {
        var pass_data = passes[pass];
        var pass_screen_data = pass_data.screens[screen];
        var frame_screen_data = frames[frame].screens[screen];
        var desc = description.get_passes ()[pass];

        for (int i = frame; i >= 0; i--) {
            if (frames[i].screens[screen].framebuffer != null) {
                frame_screen_data = frames[i].screens[screen];
                break;
            }
        }

        int next_texture = 0;
        GLFramebuffer orig;

        if (description.get_passes ()[0].deinterlacing && pass > 0) {
            // Special case for when deinterlacing is done as the first pass:
            // treat output of the implicit pass as the original value
            if (frame == 0)
                orig = passes[0].screens[screen].framebuffer;
            else
                orig = passes[0].screens[screen].history[frame - 1];
        } else {
            orig = frame_screen_data.framebuffer;
        }

        unbind_fb_texture (next_texture, orig);

        if (pass > 0) {
            var prev_pass_data = passes[pass - 1];
            var prev_pass_screen_data = prev_pass_data.screens[screen];
            GLFramebuffer framebuffer;

            if (frame > 0)
                framebuffer = prev_pass_screen_data.history[frame - 1];
            else
                framebuffer = prev_pass_screen_data.framebuffer;

            unbind_fb_texture (++next_texture, framebuffer);

            for (int i = 0; i < pass - 1; i++) {
                var nth_pass_data = passes[i];
                var nth_pass_desc = description.get_passes ()[i];
                var nth_pass_screen_data = nth_pass_data.screens[screen];

                if (nth_pass_desc.name != null) {
                    if (frame > 0)
                        framebuffer = nth_pass_screen_data.history[frame - 1];
                    else
                        framebuffer = nth_pass_screen_data.framebuffer;

                    unbind_fb_texture (++next_texture, framebuffer);
                }
            }

            for (int i = 0; i < passes.length; i++) {
                var nth_pass_data = passes[i];
                var nth_pass_desc = description.get_passes ()[i];
                var nth_pass_screen_data = nth_pass_data.screens[screen];

                if (nth_pass_desc.name != null) {
                    unbind_fb_texture (
                        ++next_texture, nth_pass_screen_data.history[frame]
                    );
                }
            }
        }

        if (desc.deinterlacing && pass > 0) {
            for (int j = 0; j < blending_frames; j++) {
                var fb = passes[pass - 1].screens[screen].history[frame + j];
                unbind_fb_texture (++next_texture, fb);
            }
        } else {
            int n_frames = desc.deinterlacing ? blending_frames : history_frames;

            int max_frame = 0;
            for (int j = 0; j < n_frames + 1; j++) {
                if (frames[frame + j].screens[screen].framebuffer == null)
                    break;

                max_frame = frame + j;
            }

            for (int j = 0; j < n_frames; j++) {
                // frames[frame] is the current frame, so we start from 1
                int index = int.min (frame + j + 1, max_frame);

                unbind_fb_texture (
                    ++next_texture, frames[index].screens[screen].framebuffer
                );
            }
        }

        foreach (var data in textures)
            unbind_texture (++next_texture, data.texture);

        GLUtils.set_active_texture (0);

        GLFramebuffer fb;

        if (frame > 0)
            fb = pass_screen_data.history[frame - 1];
        else
            fb = pass_screen_data.framebuffer;

        fb.unbind (GL_DRAW_FRAMEBUFFER);

        fb.set_data<bool> ("invalidated", false);
    }

    public void start_frame (uint frames_elapsed) requires (realized) {
        for (int i = 0; i < passes.length; i++) {
            var data = passes[i];

            if (data.history_frames == 0) {
                for (int j = 0; j < data.screens.length; j++)
                    data.screens[j].framebuffer.set_data<bool> ("invalidated", true);

                continue;
            }

            // Cycle framebuffers in history
            for (int f = 0; f < frames_elapsed; f++) {
                for (int j = 0; j < data.screens.length; j++) {
                    var screen = data.screens[j];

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

    public void end_frame (uint frames_elapsed) requires (realized) {
        for (int i = 0; i < passes.length; i++) {
            var desc = description.get_passes ()[i];
            var data = passes[i];

            data.phase = (data.phase + (int) frames_elapsed) % desc.modulo;
        }
    }

    public void set_screen_framebuffers (
        int screen,
        GLFramebuffer framebuffer,
        GLFramebuffer[] history
    ) requires (realized) {
        frames[0].screens[screen].framebuffer = framebuffer;

        for (int i = 0; i < history.length; i++) {
            assert (i + 1 < frames.length);

            frames[i + 1].screens[screen].framebuffer = history[i];
        }
    }

    public void set_metadata (bool crop_overscan) {
        this.crop_overscan = crop_overscan;
    }

    public void set_frame_data (
        int frame,
        GLFramebuffer[] framebuffers,
        Hs.InterlacingMode interlacing_mode,
        Hs.Border overscan,
        Colorburst colorburst,
        VideoFilterPlatform platform,
        Hs.Region region,
        double volume
    ) {
        var data = frames[frame];
        for (int i = 0; i < data.screens.length; i++)
            data.screens[i].framebuffer = framebuffers[i];

        data.interlacing_mode = interlacing_mode;
        data.overscan = overscan;
        data.colorburst = colorburst;
        data.platform = platform;
        data.region = region;
        data.volume = volume;
    }

    public void clear_frame_data (int frame) {
        var data = frames[frame];

        for (int i = 0; i < data.screens.length; i++)
            data.screens[i].framebuffer = null;
    }

    public int get_pass_history_length (int pass) {
        return passes[pass].history_frames;
    }

    public bool get_frame_invalidated (int frame, int pass, int screen) {
        var pass_data = passes[pass];
        var pass_screen_data = pass_data.screens[screen];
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
        // 1 for feedback
        return history_frames + blending_frames + 1;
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
            var setting = description.get_setting (key);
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
        var setting = description.get_setting (name);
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

    private void invalidate_all () {
        foreach (var pass in passes) {
            foreach (var screen in pass.screens) {
                screen.framebuffer.set_data<bool> ("invalidated", true);

                foreach (var fb in screen.history)
                    fb.set_data<bool> ("invalidated", true);
            }
        }
    }
}
