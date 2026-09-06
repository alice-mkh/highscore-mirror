// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.GamepadLayoutSega {
    internal enum Button {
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

        public static Button? from_button (Gamepad.Button button) {
            switch (button) {
                case SOUTH:
                    return A;
                case EAST:
                    return B;
                case R:
                    return C;
                case WEST:
                    return X;
                case NORTH:
                    return Y;
                case L:
                    return Z;
                default:
                    return null;
            }
        }

        public string to_string () {
            switch (this) {
                case A:
                    return "a";
                case B:
                    return "b";
                case C:
                    return "c";
                case X:
                    return "x";
                case Y:
                    return "y";
                case Z:
                    return "z";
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

    internal enum Trigger {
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

        public static Trigger? from_trigger (Gamepad.Trigger trigger) {
            switch (trigger) {
                case LEFT:
                    return L;
                case RIGHT:
                    return R;
                default:
                    return null;
            }
        }

        public string to_string () {
            switch (this) {
                case L:
                    return "l";
                case R:
                    return "r";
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

    internal Gamepad.Button? parse_button (string id) {
        var button = Button.from_string (id);
        if (button != null)
            return button.get_button ();

        foreach (var btn in Button.all ()) {
            if (id == btn.get_button ().get_id ())
                return null;
        }

        return Gamepad.Button.from_id (id);
    }

    internal Gamepad.Trigger? parse_trigger (string id) {
        var trigger = Trigger.from_string (id);

        if (trigger != null)
            return trigger.get_trigger ();

        foreach (var btn in Trigger.all ()) {
            if (id == btn.get_trigger ().get_id ())
                return null;
        }

        return Gamepad.Trigger.from_id (id);
    }

    internal Gamepad.Stick? parse_stick (string id) {
        return Gamepad.Stick.from_id (id);
    }

    internal string? get_button_id (Gamepad.Button button) {
        var sega_button = Button.from_button (button);
        if (sega_button != null)
            return sega_button.to_string ();

        return button.get_id ();
    }

    internal string? get_trigger_id (Gamepad.Trigger trigger) {
        var sega_trigger = Trigger.from_trigger (trigger);
        if (sega_trigger != null)
            return sega_trigger.to_string ();

        return trigger.get_id ();
    }

    internal string? get_stick_id (Gamepad.Stick stick) {
        return stick.get_id ();
    }

    internal Gamepad.Button[] get_select_buttons () {
        return { Button.A.get_button (), Button.C.get_button () };
    }

    internal Gamepad.Button[] get_cancel_buttons () {
        return { Button.B.get_button () };
    }

    internal Gamepad.Button[] get_face_buttons () {
        return {
            Button.A.get_button (),
            Button.B.get_button (),
            Button.C.get_button (),
            Button.X.get_button (),
            Button.Y.get_button (),
            Button.Z.get_button (),
        };
    }
}
