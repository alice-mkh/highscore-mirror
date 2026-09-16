// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.CRTMask {
    NONE,
    DOT_MASK,
    SLOT_MASK,
    APERTURE_GRILLE;

    public static CRTMask[] all () {
        return { NONE, DOT_MASK, SLOT_MASK, APERTURE_GRILLE };
    }

    public static CRTMask? from_string (string str) {
        if (str == "none")
            return NONE;
        if (str == "dot-mask")
            return DOT_MASK;
        if (str == "slot-mask")
            return SLOT_MASK;
        if (str == "aperture-grille")
            return APERTURE_GRILLE;
        return null;
    }

    public string to_string () {
        switch (this) {
            case NONE:
                return "none";
            case DOT_MASK:
                return "dot-mask";
            case SLOT_MASK:
                return "slot-mask";
            case APERTURE_GRILLE:
                return "aperture-grille";
            default:
                assert_not_reached ();
        }
    }

    public string get_display_name () {
        switch (this) {
            case NONE:
                return _("None");
            case DOT_MASK:
                return _("Dot Mask");
            case SLOT_MASK:
                return _("Slot Mask");
            case APERTURE_GRILLE:
                return _("Aperture Grille");
            default:
                assert_not_reached ();
        }
    }
}
