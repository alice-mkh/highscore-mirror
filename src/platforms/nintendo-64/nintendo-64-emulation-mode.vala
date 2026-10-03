// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Nintendo64.EmulationMode {
    public string to_display_name (Hs.Nintendo64EmulationMode mode) {
        switch (mode) {
            case HLE:
                return _("Performance");
            case LLE:
                return _("Accuracy");
            default:
                assert_not_reached ();
        }
    }
}
