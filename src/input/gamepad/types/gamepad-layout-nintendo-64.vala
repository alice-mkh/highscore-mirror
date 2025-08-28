// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.GamepadLayoutNintendo64 {
    public enum Button {
        A, B, C_UP, C_DOWN, C_LEFT, C_RIGHT;

        public static Button[] all () {
            return { A, B, C_UP, C_DOWN, C_LEFT, C_RIGHT };
        }

        public Gamepad.Button get_button () {
            switch (this) {
                case A:
                    return EAST;
                case B:
                    return SOUTH;
                case C_UP:
                    return MISC1;
                case C_LEFT:
                    return MISC2;
                case C_DOWN:
                    return MISC3;
                case C_RIGHT:
                    return MISC4;
                default:
                    assert_not_reached ();
            }
        }

        public static Button? from_string (string str) {
            if (str == "a")
                return A;

            if (str == "b")
                return B;

            if (str == "c-up")
                return C_UP;

            if (str == "c-down")
                return C_DOWN;

            if (str == "c-left")
                return C_LEFT;

            if (str == "c-right")
                return C_RIGHT;

            return null;
        }
    }

    public enum Trigger {
        Z_LEFT, Z_RIGHT;

        public static Trigger[] all () {
            return { Z_LEFT, Z_RIGHT };
        }

        public Gamepad.Trigger get_trigger () {
            switch (this) {
                case Z_LEFT:
                    return LEFT;
                case Z_RIGHT:
                    return RIGHT;
                default:
                    assert_not_reached ();
            }
        }

        public static Trigger? from_string (string str) {
            if (str == "z-left")
                return Z_LEFT;

            if (str == "z-right")
                return Z_RIGHT;

            return null;
        }
    }

    public Gamepad.Button? parse_button (string id) {
        var button = Button.from_string (id);
        if (button != null)
            return button.get_button ();

        foreach (var btn in Button.all ()) {
            if (id == btn.get_button ().get_id ())
                return null;
        }

        return Gamepad.Button.from_id (id);
    }

    public Gamepad.Trigger? parse_trigger (string id) {
        var trigger = Trigger.from_string (id);

        if (trigger != null)
            return trigger.get_trigger ();

        foreach (var btn in Trigger.all ()) {
            if (id == btn.get_trigger ().get_id ())
                return null;
        }

        return Gamepad.Trigger.from_id (id);
    }

    public Gamepad.Stick? parse_stick (string id) {
        if (id == "stick")
            return Gamepad.Stick.LEFT;

        return null;
    }

    public Gamepad.Button[] get_select_buttons () {
        return { Button.A.get_button () };
    }

    public Gamepad.Button[] get_cancel_buttons () {
        return { Button.B.get_button () };
    }
}
