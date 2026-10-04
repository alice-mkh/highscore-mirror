// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.DeinterlacingMode {
    WEAVE,
    BOB,
    LINEAR,
    MEAN,
    BLEND,
    ODD_ONLY,
    EVEN_ONLY;

    public string get_display_name () {
        switch (this) {
            case WEAVE:
                return _("Weave");
            case BOB:
                return _("Bob");
            case LINEAR:
                return _("Linear");
            case MEAN:
                return _("Mean");
            case BLEND:
                return _("Blend");
            case ODD_ONLY:
                return _("Top Only");
            case EVEN_ONLY:
                return _("Bottom Only");
            default:
                assert_not_reached ();
        }
    }

    public float get_height () {
        switch (this) {
            case BOB:
            case MEAN:
            case ODD_ONLY:
            case EVEN_ONLY:
                return 1.0f;
            case WEAVE:
            case LINEAR:
            case BLEND:
                return 2.0f;
            default:
                assert_not_reached ();
        }
    }

    public int get_frames () {
        switch (this) {
            case BOB:
            case LINEAR:
                return 0;
            case WEAVE:
            case MEAN:
            case BLEND:
            case ODD_ONLY:
            case EVEN_ONLY:
                return 1;
            default:
                assert_not_reached ();
        }
    }
}
