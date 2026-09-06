// This file is part of Highscore. License: GPL-3.0-or-later

internal enum Highscore.DpadBehavior {
    DEFAULT,
    LOOSE,
    THUMBSTICK;

    public string to_string () {
        switch (this) {
            case DEFAULT:
                return "default";
            case LOOSE:
                return "loose";
            case THUMBSTICK:
                return "thumbstick";
            default:
                assert_not_reached ();
        }
    }

    public static DpadBehavior? from_string (string str) {
        if (str == "default")
            return DEFAULT;

        if (str == "loose")
            return LOOSE;

        if (str == "thumbstick")
            return THUMBSTICK;

        return null;
    }
}
