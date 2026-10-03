// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.PlayStation.AnalogMode {
    AUTO,
    DIGITAL,
    ANALOG;

    public string get_display_name () {
        switch (this) {
            case AUTO:
                return _("Automatic");
            case DIGITAL:
                return _("Digital");
            case ANALOG:
                return _("Analog");
            default:
                assert_not_reached ();
        }
    }
}
