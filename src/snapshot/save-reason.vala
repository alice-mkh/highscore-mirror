// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.SaveReason {
    MANUAL,
    QUICK_SAVE,
    AUTOSAVE,
    LOAD,
    CLOSE,
    RESTART,
    POWER_OFF;

    public bool is_persistent () {
        return this == MANUAL || this == QUICK_SAVE;
    }

    public bool needs_state () {
        return this != POWER_OFF;
    }

    public string to_string () {
        switch (this) {
            case MANUAL:
                return "manual";
            case QUICK_SAVE:
                return "quick-save";
            case AUTOSAVE:
                return "autosave";
            case LOAD:
                return "load";
            case CLOSE:
                return "close";
            case RESTART:
                return "restart";
            case POWER_OFF:
                return "power-off";
            default:
                assert_not_reached ();
        }
    }

    public static SaveReason? from_string (string value) {
        if (value == "manual")
            return MANUAL;

        if (value == "quick-save")
            return QUICK_SAVE;

        if (value == "autosave")
            return AUTOSAVE;

        if (value == "load")
            return LOAD;

        if (value == "close")
            return CLOSE;

        if (value == "restart")
            return RESTART;

        if (value == "poweroff" || value == "power-off")
            return POWER_OFF;

        return null;
    }
}
