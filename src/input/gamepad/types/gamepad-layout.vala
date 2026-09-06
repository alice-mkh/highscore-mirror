// This file is part of Highscore. License: GPL-3.0-or-later

internal enum Highscore.GamepadLayout {
    STANDARD,
    NINTENDO_64,
    SEGA;

    public const int N_LAYOUTS = 3;

    public static GamepadLayout[] all () {
        return { STANDARD, NINTENDO_64, SEGA };
    }

    public string to_string () {
        switch (this) {
            case STANDARD:
                return "standard";

            case NINTENDO_64:
                return "nintendo-64";

            case SEGA:
                return "sega";

            default:
                assert_not_reached ();
        }
    }

    public static GamepadLayout? from_string (string str) {
        if (str == "standard")
            return STANDARD;

        if (str == "nintendo-64")
            return NINTENDO_64;

        if (str == "sega")
            return SEGA;

        return null;
    }

    public Gamepad.Button? parse_button (string id) {
        switch (this) {
            case STANDARD:
                return Gamepad.Button.from_id (id);
            case NINTENDO_64:
                return GamepadLayoutNintendo64.parse_button (id);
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
            case NINTENDO_64:
                return GamepadLayoutNintendo64.parse_trigger (id);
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
            case NINTENDO_64:
                return GamepadLayoutNintendo64.parse_stick (id);
            case SEGA:
                return GamepadLayoutSega.parse_stick (id);
            default:
                assert_not_reached ();
        }
    }

    public string? get_button_id (Gamepad.Button button) {
        switch (this) {
            case STANDARD:
                return button.get_id ();
            case NINTENDO_64:
                return GamepadLayoutNintendo64.get_button_id (button);
            case SEGA:
                return GamepadLayoutSega.get_button_id (button);
            default:
                assert_not_reached ();
        }
    }

    public string? get_trigger_id (Gamepad.Trigger trigger) {
        switch (this) {
            case STANDARD:
                return trigger.get_id ();
            case NINTENDO_64:
                return GamepadLayoutNintendo64.get_trigger_id (trigger);
            case SEGA:
                return GamepadLayoutSega.get_trigger_id (trigger);
            default:
                assert_not_reached ();
        }
    }

    public string? get_stick_id (Gamepad.Stick stick) {
        switch (this) {
            case STANDARD:
                return stick.get_id ();
            case NINTENDO_64:
                return GamepadLayoutNintendo64.get_stick_id (stick);
            case SEGA:
                return GamepadLayoutSega.get_stick_id (stick);
            default:
                assert_not_reached ();
        }
    }

    public bool get_can_invert_navigation () {
        switch (this) {
            case STANDARD:
            case NINTENDO_64:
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
            case NINTENDO_64:
                return false;
            case SEGA:
                return true;
            default:
                assert_not_reached ();
        }
    }
}
