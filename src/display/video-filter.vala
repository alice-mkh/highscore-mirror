// This file is part of Highscore. License: GPL-3.0+.

using GL;

public struct Highscore.VideoFilterAttribution {
    string shader_name;
    Gtk.License license;
    string[] authors;
    string origin;
}

public enum Highscore.VideoFilter {
    SHARP,
    AANN,
    SMOOTH;

    public static VideoFilter[] all () {
        return { SHARP, AANN, SMOOTH, };
    }

    public string to_string () {
        switch (this) {
            case SHARP:
                return "sharp";
            case AANN:
                return "aann";
            case SMOOTH:
                return "smooth";
            default:
                assert_not_reached ();
        }
    }

    public static VideoFilter? from_string (string str) {
        if (str == "sharp")
            return SHARP;
        if (str == "aann")
            return AANN;
        if (str == "smooth")
            return SMOOTH;

        return null;
    }

    public string get_display_name () {
        switch (this) {
            case SHARP:
                return _("Sharp");
            case AANN:
                return _("Anti-Aliased");
            case SMOOTH:
                return _("Smooth");
            default:
                assert_not_reached ();
        }
    }

    public string get_shader_path () {
        string dir = "/app/drey/Highscore/display/glsl/filters";

        switch (this) {
            case SHARP:
                return @"$dir/sharp.glsl";
            case AANN:
                return @"$dir/aann.glsl";
            case SMOOTH:
                return @"$dir/smooth.glsl";
            default:
                assert_not_reached ();
        }
    }

    public GLenum get_texture_min_filter () {
        switch (this) {
            case SHARP:
                return GL_NEAREST;
            case AANN:
                return GL_NEAREST;
            case SMOOTH:
                return GL_LINEAR;
            default:
                assert_not_reached ();
        }
    }

    public GLenum get_texture_mag_filter () {
        switch (this) {
            case SHARP:
                return GL_NEAREST;
            case AANN:
                return GL_NEAREST;
            case SMOOTH:
                return GL_LINEAR;
            default:
                assert_not_reached ();
        }
    }

    public GLenum get_texture_wrap () {
        switch (this) {
            case SHARP:
                return GL_CLAMP_TO_BORDER;
            case AANN:
                return GL_CLAMP_TO_EDGE;
            case SMOOTH:
                return GL_CLAMP_TO_EDGE;
            default:
                assert_not_reached ();
        }
    }

    public VideoFilterAttribution? get_attribution () {
        switch (this) {
            case SHARP:
                return null;
            case AANN:
                return {
                    "AANN Shader",
                    MIT_X11,
                    { "nyanpasu6", "wareya" },
                    "https://github.com/hizzlekizzle/quark-shaders/tree/master/AANN.shader",
                };
            case SMOOTH:
                return {
                    "Bicubic Shader",
                    GPL_2_0,
                    { "hunterk" },
                    "https://github.com/hizzlekizzle/quark-shaders/tree/master/Bicubic.shader",
                };
            default:
                assert_not_reached ();
        }

    }

    public static void bind_settings (
        Settings settings,
        string key,
        Object obj,
        string prop,
        SettingsBindFlags flags
    ) {
        settings.bind_with_mapping (
            key, obj, prop, flags,
            (value, variant, user_data) => {
                var str = variant.get_string ();
                var mode = from_string (str);

                if (mode == null) {
                    critical ("Unknown video filter: %s", str);
                    value = AANN;
                } else {
                    value = (VideoFilter) mode;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                var mode = (VideoFilter) value.get_enum ();
                return mode.to_string ();
            },
            null, null
        );
    }
}
