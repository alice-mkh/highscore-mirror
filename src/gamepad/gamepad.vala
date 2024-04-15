// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Gamepad : Object {
    public signal void button_pressed (Button button);
    public signal void button_released (Button button);
    public signal void analog_moved (Analog analog, double x, double y);

    private struct ButtonData {
        string id;
        string sdl_name;
        int code;
    }

    public enum Button {
        UP, DOWN, LEFT, RIGHT, NORTH, SOUTH, WEST, EAST,
        SELECT, START, L, R, L2, R2, L3, R3, HOME;

        public string get_id () {
            return BUTTON_DATA[this].id;
        }

        public int get_code () {
            return BUTTON_DATA[this].code;
        }

        public string get_sdl_name () {
            return BUTTON_DATA[this].sdl_name;
        }

        public static Button[] all () {
            return {
                UP, DOWN, LEFT, RIGHT, NORTH, SOUTH, WEST, EAST,
                SELECT, START, L, R, L2, R2, L3, R3, HOME,
            };
        }
    }

    private const ButtonData[] BUTTON_DATA = {
        { "up",     "dpup",          Linux.Input.BTN_DPAD_UP },
        { "down",   "dpdown",        Linux.Input.BTN_DPAD_DOWN },
        { "left",   "dpleft",        Linux.Input.BTN_DPAD_LEFT },
        { "right",  "dpright",       Linux.Input.BTN_DPAD_RIGHT },
        { "north",  "y",             Linux.Input.BTN_X },
        { "south",  "a",             Linux.Input.BTN_A },
        { "west",   "x",             Linux.Input.BTN_Y },
        { "east",   "b",             Linux.Input.BTN_B },
        { "select", "back",          Linux.Input.BTN_SELECT },
        { "start",  "start",         Linux.Input.BTN_START },
        { "l",      "leftshoulder",  Linux.Input.BTN_TL },
        { "r",      "rightshoulder", Linux.Input.BTN_TR },
        { "l2",     "lefttrigger",   Linux.Input.BTN_TL2 },
        { "r2",     "righttrigger",  Linux.Input.BTN_TR2 },
        { "l3",     "leftstick",     Linux.Input.BTN_THUMBL },
        { "r3",     "rightstick",    Linux.Input.BTN_THUMBR },
        { "home",   "guide",         Linux.Input.BTN_MODE },
    };

    public const int N_BUTTONS = 17;

    private struct AnalogData {
        string id;
        string x_sdl_name;
        string y_sdl_name;
        int x_code;
        int y_code;
        Button button;
    }

    public enum Analog {
        LEFT, RIGHT;

        public string get_id () {
            return ANALOG_DATA[this].id;
        }

        public int get_x_code () {
            return ANALOG_DATA[this].x_code;
        }

        public int get_y_code () {
            return ANALOG_DATA[this].y_code;
        }

        public string get_x_sdl_name () {
            return ANALOG_DATA[this].x_sdl_name;
        }

        public string get_y_sdl_name () {
            return ANALOG_DATA[this].y_sdl_name;
        }

        public Button get_button () {
            return ANALOG_DATA[this].button;
        }

        public static Analog[] all () {
            return { LEFT, RIGHT };
        }
    }

    private const AnalogData[] ANALOG_DATA = {
        { "left",  "leftx",  "lefty",  Linux.Input.ABS_X,  Linux.Input.ABS_Y,  L3 },
        { "right", "rightx", "righty", Linux.Input.ABS_RX, Linux.Input.ABS_RY, R3 },
    };

    public const int N_ANALOGS = 2;

    public Manette.Device device { get; construct; }

    private bool[] buttons;
    private double[] axes;

    private HashTable<int, Button> button_mapping;

    public Gamepad (Manette.Device device) {
        Object (device: device);
    }

    construct {
        button_mapping = new HashTable<int, Button> (direct_hash, direct_equal);

        foreach (var button in Button.all ())
            button_mapping[button.get_code ()] = button;

        buttons = new bool[N_BUTTONS];
        axes = new double[N_ANALOGS * 2];

        device.button_press_event.connect (button_pressed_cb);
        device.button_release_event.connect (button_released_cb);
        device.absolute_axis_event.connect (absolute_axis_cb);

        var settings = create_settings ();

        if (settings.get_user_value ("type") == null) {
            // Auto-detect the type

            var t = GamepadType.detect (device.get_name ()) ?? GamepadType.get_default ();

            settings.set_string ("type", t.id);
        }
    }

    public bool get_button_pressed (Button button) {
        return buttons[button];
    }

    public double get_analog_x (Analog analog) {
        return axes[analog * 2];
    }

    public double get_analog_y (Analog analog) {
        return axes[analog * 2 + 1];
    }

    public bool get_supports_rumble () {
        return device.has_rumble ();
    }

    public string get_name () {
        return device.get_name ();
    }

    private void button_pressed_cb (Manette.Event event) {
        uint16 button_code;

        if (!event.get_button (out button_code))
            return;

        if (!(button_code in button_mapping))
            return;

        var button = button_mapping[button_code];

        buttons[button] = true;

        button_pressed (button);
    }

    private void button_released_cb (Manette.Event event) {
        uint16 button_code;

        if (!event.get_button (out button_code))
            return;

        if (!(button_code in button_mapping))
            return;

        var button = button_mapping[button_code];

        buttons[button] = false;

        button_released (button);
    }

    private void absolute_axis_cb (Manette.Event event) {
        int axis;
        double value;

        if (!event.get_absolute (out axis, out value))
            return;

        Analog? analog = null;
        bool y = false;

        foreach (var a in Analog.all ()) {
            var x_code = a.get_x_code ();
            var y_code = a.get_y_code ();

            if (axis == x_code || axis == y_code) {
                analog = a;
                y = axis == y_code;
                break;
            }
        }

        if (analog == null)
            return;

        axes[analog * 2 + (y ? 1 : 0)] = value;

        analog_moved (analog, axes[analog * 2], axes[analog * 2 + 1]);
    }

    public Settings create_settings () {
        var guid = device.get_guid ();

        return new Settings.with_path (
            "org.gnome.World.Highscore2.gamepad",
            @"/org/gnome/World/Highscore2/gamepad/$guid/"
        );
    }
}
