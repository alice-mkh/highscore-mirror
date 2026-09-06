// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.GamepadLayoutNintendo64 {
    internal enum Button {
        A, B, C_UP, C_LEFT, C_DOWN, C_RIGHT;

        public static Button[] all () {
            return { A, B, C_UP, C_LEFT, C_DOWN, C_RIGHT };
        }

        public Gamepad.Button get_button () {
            switch (this) {
                case A:
                    return SOUTH;
                case B:
                    return EAST;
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

        public static Button? from_button (Gamepad.Button button) {
            switch (button) {
                case SOUTH:
                    return A;
                case EAST:
                    return B;
                case MISC1:
                    return C_UP;
                case MISC2:
                    return C_LEFT;
                case MISC3:
                    return C_DOWN;
                case MISC4:
                    return C_RIGHT;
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
                case C_UP:
                    return "c-up";
                case C_LEFT:
                    return "c-left";
                case C_DOWN:
                    return "c-down";
                case C_RIGHT:
                    return "c-right";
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

            if (str == "c-left")
                return C_LEFT;

            if (str == "c-down")
                return C_DOWN;

            if (str == "c-right")
                return C_RIGHT;

            return null;
        }
    }

    internal enum Trigger {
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

        public static Trigger? from_trigger (Gamepad.Trigger trigger) {
            switch (trigger) {
                case LEFT:
                    return Z_LEFT;
                case RIGHT:
                    return Z_RIGHT;
                default:
                    return null;
            }
        }

        public string to_string () {
            switch (this) {
                case Z_LEFT:
                    return "z-left";
                case Z_RIGHT:
                    return "z-right";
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
        if (id == "stick")
            return Gamepad.Stick.LEFT;

        return null;
    }

    internal string? get_button_id (Gamepad.Button button) {
        var n64_button = Button.from_button (button);
        if (n64_button != null)
            return n64_button.to_string ();

        return button.get_id ();
    }

    internal string? get_trigger_id (Gamepad.Trigger trigger) {
        var n64_trigger = Trigger.from_trigger (trigger);
        if (n64_trigger != null)
            return n64_trigger.to_string ();

        return trigger.get_id ();
    }

    internal string? get_stick_id (Gamepad.Stick stick) {
        if (stick == LEFT)
            return "stick";

        return null;
    }

    internal Gamepad.Button[] get_select_buttons () {
        return { Button.A.get_button () };
    }

    internal Gamepad.Button[] get_cancel_buttons () {
        return { Button.B.get_button () };
    }

    internal Gamepad.Button[] get_face_buttons () {
        return {
            Button.A.get_button (),
            Button.B.get_button (),
        };
    }

    internal Gamepad.Button[] get_c_buttons () {
        return {
            Button.C_UP.get_button (),
            Button.C_LEFT.get_button (),
            Button.C_DOWN.get_button (),
            Button.C_RIGHT.get_button (),
        };
    }
}
