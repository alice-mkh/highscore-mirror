// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore {
    public const int N_GAMEPAD_LAYOUTS = 2;
}

public enum Highscore.GamepadLayout {
    STANDARD,
    SEGA;

    public const int N_LAYOUTS = 2;

    public static GamepadLayout? from_string (string str) {
        if (str == "standard")
            return STANDARD;

        if (str == "sega")
            return SEGA;

        return null;
    }

    public Gamepad.Button? parse_button (string id) {
        switch (this) {
            case STANDARD:
                return Gamepad.Button.from_id (id);
            case SEGA:
                return GamepadLayoutSega.parse_button (id);
            default:
                assert_not_reached ();
        }
    }

    public Gamepad.Trigger? parse_trigger (string id) {
        switch (this) {
            case STANDARD:
                return Gamepad.Trigger.from_id (id);
            case SEGA:
                return GamepadLayoutSega.parse_trigger (id);
            default:
                assert_not_reached ();
        }
    }

    public Gamepad.Stick? parse_stick (string id) {
        switch (this) {
            case STANDARD:
                return Gamepad.Stick.from_id (id);
            case SEGA:
                return GamepadLayoutSega.parse_stick (id);
            default:
                assert_not_reached ();
        }
    }

    public bool get_can_invert_navigation () {
        switch (this) {
            case STANDARD:
                return true;
            case SEGA:
                return false;
            default:
                assert_not_reached ();
        }
    }

    public bool get_use_triggers_for_navigation () {
        switch (this) {
            case STANDARD:
                return false;
            case SEGA:
                return true;
            default:
                assert_not_reached ();
        }
    }
}
