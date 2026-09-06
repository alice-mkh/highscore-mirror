// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.InputDirection {
    UP,
    DOWN,
    LEFT,
    RIGHT;

    public const int N_DIRECTIONS = 4;

    public static InputDirection? from_string (string str) {
        if (str == "up")
            return UP;
        if (str == "down")
            return DOWN;
        if (str == "left")
            return LEFT;
        if (str == "right")
            return RIGHT;
        return null;
    }

    public string to_string () {
        switch (this) {
            case UP:
                return "up";
            case DOWN:
                return "down";
            case LEFT:
                return "left";
            case RIGHT:
                return "right";
            default:
                assert_not_reached ();
        }
    }

    public string get_display_name () {
        switch (this) {
            case UP:
                return _("Up");
            case DOWN:
                return _("Down");
            case LEFT:
                return _("Left");
            case RIGHT:
                return _("Right");
            default:
                assert_not_reached ();
        }
    }

    public string get_symbol () {
        switch (this) {
            case UP:
                return _("↑");
            case DOWN:
                return _("↓");
            case LEFT:
                return _("←");
            case RIGHT:
                return _("→");
            default:
                assert_not_reached ();
        }
    }

    public int get_x () {
        switch (this) {
            case UP:
            case DOWN:
                return 0;
            case LEFT:
                return -1;
            case RIGHT:
                return 1;
            default:
                assert_not_reached ();
        }
    }

    public int get_y () {
        switch (this) {
            case UP:
                return -1;
            case DOWN:
                return 1;
            case LEFT:
            case RIGHT:
                return 0;
            default:
                assert_not_reached ();
        }
    }

    public InputDirection opposite () {
        switch (this) {
            case UP:
                return DOWN;
            case DOWN:
                return UP;
            case LEFT:
                return RIGHT;
            case RIGHT:
                return LEFT;
            default:
                assert_not_reached ();
        }
    }

    public InputDirection rotate_clockwise () {
        switch (this) {
            case UP:
                return LEFT;
            case DOWN:
                return RIGHT;
            case LEFT:
                return DOWN;
            case RIGHT:
                return UP;
            default:
                assert_not_reached ();
        }
    }

    public InputDirection rotate_counterclockwise () {
        switch (this) {
            case UP:
                return RIGHT;
            case DOWN:
                return LEFT;
            case LEFT:
                return UP;
            case RIGHT:
                return DOWN;
            default:
                assert_not_reached ();
        }
    }

#if !TESTS
    public Gamepad.Button get_button () {
        switch (this) {
            case UP:
                return Gamepad.Button.UP;
            case DOWN:
                return Gamepad.Button.DOWN;
            case LEFT:
                return Gamepad.Button.LEFT;
            case RIGHT:
                return Gamepad.Button.RIGHT;
            default:
                assert_not_reached ();
        }
    }
#endif

    public Gtk.DirectionType get_focus_direction () {
        switch (this) {
            case UP:
                return Gtk.DirectionType.UP;
            case DOWN:
                return Gtk.DirectionType.DOWN;
            case LEFT:
                return Gtk.DirectionType.LEFT;
            case RIGHT:
                return Gtk.DirectionType.RIGHT;
            default:
                assert_not_reached ();
        }
    }

#if !TESTS
    public static InputDirection? from_button (Gamepad.Button button) {
        switch (button) {
            case Gamepad.Button.UP:
                return UP;
            case Gamepad.Button.DOWN:
                return DOWN;
            case Gamepad.Button.LEFT:
                return LEFT;
            case Gamepad.Button.RIGHT:
                return RIGHT;
            default:
                return null;
        }
    }
#endif

    public static InputDirection[] all () {
        return { UP, DOWN, LEFT, RIGHT };
    }
}
