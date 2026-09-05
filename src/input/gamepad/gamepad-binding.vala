// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.GamepadBindingType {
    DPAD,
    BUTTON,
    TRIGGER,
    STICK;
}

public struct Highscore.GamepadBinding {
    GamepadBindingType type;
    Gamepad.Button? button;
    Gamepad.Trigger? trigger;
    Gamepad.Stick? stick;
    InputDirection? direction;

    public static uint hash (GamepadBinding? binding) {
        if (binding == null)
            return -1;

        switch (binding.type) {
            case DPAD:
                return 0;
            case BUTTON:
                return 0xF + (int) (!) binding.button;
            case TRIGGER:
                return 0xFFF + (int) (!) binding.trigger;
            case STICK:
                if (binding.direction != null)
                    return 0xFFFF + (int) (!) binding.stick * 10 + (int) (!) binding.direction;
                else
                    return 0xFFFF + (int) (!) binding.stick * 10 + 5;
            default:
                assert_not_reached ();
        }
    }

    public static bool equal (GamepadBinding? a, GamepadBinding? b) {
        if (a == null || b == null)
            return a == b;

        return a.type == b.type &&
               a.button == b.button &&
               a.trigger == b.trigger &&
               a.stick == b.stick &&
               a.direction == b.direction;
    }

    public static int compare (GamepadBinding? a, GamepadBinding? b) {
        if (a == null && b == null)
            return 0;
        if (a == null)
            return -1;
        if (b == null)
            return 1;

        if (a.type < b.type)
            return -1;
        if (a.type > b.type)
            return 1;

        switch (a.type) {
            case DPAD:
                break;
            case BUTTON:
                if (a.button < b.button)
                    return -1;
                if (a.button > b.button)
                    return 1;
                break;
            case TRIGGER:
                if (a.trigger < b.trigger)
                    return -1;
                if (a.trigger > b.trigger)
                    return 1;
                break;
            case STICK:
                if (a.stick < b.stick)
                    return -1;
                if (a.stick > b.stick)
                    return 1;
                if (a.direction != null && b.direction != null) {
                    var a_dir = (!) a.direction;
                    var b_dir = (!) b.direction;

                    if (a_dir < b_dir)
                        return -1;
                    if (a_dir > b_dir)
                        return 1;
                }
                break;
            default:
                assert_not_reached ();
        }

        return 0;
    }

    public static GamepadBinding for_dpad () {
        return {
            type: DPAD,
            button: null,
            trigger: null,
            stick: null,
            direction: null
        };
    }

    public static GamepadBinding for_button (Gamepad.Button button) {
        return {
            type: BUTTON,
            button: button,
            trigger: null,
            stick: null,
            direction: null
        };
    }

    public static GamepadBinding for_trigger (Gamepad.Trigger trigger) {
        return {
            type: TRIGGER,
            button: null,
            trigger: trigger,
            stick: null,
            direction: null
        };
    }

    public static GamepadBinding for_stick (Gamepad.Stick stick, InputDirection? dir) {
        return {
            type: STICK,
            button: null,
            trigger: null,
            stick: stick,
            direction: dir
        };
    }
}
