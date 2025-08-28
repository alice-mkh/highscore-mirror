// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.GamepadLayoutSega {
    public enum Button {
        A, B, C, X, Y, Z;

        public static Button[] all () {
            return { A, B, C, X, Y, Z };
        }

        public Gamepad.Button get_button () {
            switch (this) {
                case A:
                    return SOUTH;
                case B:
                    return EAST;
                case C:
                    return R;
                case X:
                    return WEST;
                case Y:
                    return NORTH;
                case Z:
                    return L;
                default:
                    assert_not_reached ();
            }
        }

        public static Button? from_string (string str) {
            if (str == "a")
                return A;

            if (str == "b")
                return B;

            if (str == "c")
                return C;

            if (str == "x")
                return X;

            if (str == "y")
                return Y;

            if (str == "z")
                return Z;

            return null;
        }
    }

    public enum Trigger {
        L, R;

        public static Trigger[] all () {
            return { L, R };
        }

        public Gamepad.Trigger get_trigger () {
            switch (this) {
                case L:
                    return LEFT;
                case R:
                    return RIGHT;
                default:
                    assert_not_reached ();
            }
        }

        public static Trigger? from_string (string str) {
            if (str == "l")
                return L;

            if (str == "r")
                return R;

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
        return Gamepad.Stick.from_id (id);
    }

    public Gamepad.Button[] get_select_buttons () {
        return { Button.A.get_button (), Button.C.get_button () };
    }

    public Gamepad.Button[] get_cancel_buttons () {
        return { Button.B.get_button () };
    }
}
