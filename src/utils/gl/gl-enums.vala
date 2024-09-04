// This file is part of Highscore. License: GPL-3.0-or-later

using GL;

public enum Highscore.GLWrapMode {
    BORDER,
    EDGE,
    REPEAT;

    public GLenum to_gl_enum () {
        switch (this) {
            case BORDER:
                return GL_CLAMP_TO_BORDER;
            case EDGE:
                return GL_CLAMP_TO_EDGE;
            case REPEAT:
                return GL_REPEAT;
            default:
                assert_not_reached ();
        }
    }

    public string to_string () {
        switch (this) {
            case BORDER:
                return "border";
            case EDGE:
                return "edge";
            case REPEAT:
                return "repeat";
            default:
                assert_not_reached ();
        }
    }

    public static GLWrapMode? from_string (string wrap_str) {
        if (wrap_str == "border")
            return BORDER;

        if (wrap_str == "edge")
            return EDGE;

        if (wrap_str == "repeat")
            return REPEAT;

        warning ("Unknown wrap mode: %s", wrap_str);
        return null;
    }
}

public enum Highscore.GLFilterMode {
    NEAREST,
    LINEAR;

    public GLenum to_gl_enum () {
        switch (this) {
            case NEAREST:
                return GL_NEAREST;
            case LINEAR:
                return GL_LINEAR;
            default:
                assert_not_reached ();
        }
    }

    public string to_string () {
        switch (this) {
            case NEAREST:
                return "nearest";
            case LINEAR:
                return "linear";
            default:
                assert_not_reached ();
        }
    }

    public static GLFilterMode? from_string (string filter_str) {
        if (filter_str == "nearest")
            return NEAREST;

        if (filter_str == "linear")
            return LINEAR;

        warning ("Unknown filter mode: %s", filter_str);
        return null;
    }
}
