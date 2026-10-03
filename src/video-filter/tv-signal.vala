// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.TVSignal {
    RF,
    COMPOSITE,
    SVIDEO,
    RGB;

    public static TVSignal[] all () {
        return { RF, COMPOSITE, SVIDEO, RGB };
    }

    public static TVSignal? from_string (string str) {
        if (str == "rf")
            return RF;
        if (str == "composite")
            return COMPOSITE;
        if (str == "svideo")
            return SVIDEO;
        if (str == "rgb")
            return RGB;
        return null;
    }

    public string to_string () {
        switch (this) {
            case RF:
                return "rf";
            case COMPOSITE:
                return "composite";
            case SVIDEO:
                return "svideo";
            case RGB:
                return "rgb";
            default:
                assert_not_reached ();
        }
    }

    public string get_display_name () {
        switch (this) {
            case RF:
                return _("RF");
            case COMPOSITE:
                return _("Composite");
            case SVIDEO:
                return _("S-Video");
            case RGB:
                return _("RGB");
            default:
                assert_not_reached ();
        }
    }
}
