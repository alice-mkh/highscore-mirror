// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Gamepad : Object {
    public signal void button_pressed (Button button);
    public signal void button_released (Button button);
    public signal void trigger_moved (Trigger trigger, double pressure);
    public signal void stick_moved (Stick stick, double x, double y);

    public signal void missing_changed ();

    private struct ButtonData {
        string id;
        string sdl_name;
        Manette.Button button;
    }

    public enum Button {
        UP, DOWN, LEFT, RIGHT, NORTH, SOUTH, WEST, EAST,
        SELECT, START, L, R, L3, R3, L4, R4, L5, R5,
        HOME, MISC1, MISC2, MISC3, MISC4, MISC5, MISC6, TOUCHPAD;

        public string get_id () {
            return BUTTON_DATA[this].id;
        }

        public static Button? from_id (string str) {
            foreach (var button in all ()) {
                if (str == button.get_id ())
                    return button;
            }

            return null;
        }

        public Manette.Button get_button () {
            return BUTTON_DATA[this].button;
        }

        public string get_sdl_name () {
            return BUTTON_DATA[this].sdl_name;
        }

        public static Button[] all () {
            return {
                UP, DOWN, LEFT, RIGHT, NORTH, SOUTH, WEST, EAST,
                SELECT, START, L, R, L3, R3, L4, R4, L5, R5,
                HOME, MISC1, MISC2, MISC3, MISC4, MISC5, MISC6, TOUCHPAD,
            };
        }

        public InputDirection? get_direction () {
            switch (this) {
                case UP:
                    return InputDirection.UP;
                case DOWN:
                    return InputDirection.DOWN;
                case LEFT:
                    return InputDirection.LEFT;
                case RIGHT:
                    return InputDirection.RIGHT;
                default:
                    return null;
            }
        }

        public static Gamepad.Button from_direction (InputDirection dir) {
            switch (dir) {
                case InputDirection.UP:
                    return UP;
                case InputDirection.DOWN:
                    return DOWN;
                case InputDirection.LEFT:
                    return LEFT;
                case InputDirection.RIGHT:
                    return RIGHT;
                default:
                    assert_not_reached ();
            }
        }

        public static uint hash (Button button) {
            return button;
        }

        public static bool equal (Button a, Button b) {
            return a == b;
        }
    }

    private const ButtonData[] BUTTON_DATA = {
        { "up",       "dpup",          DPAD_UP },
        { "down",     "dpdown",        DPAD_DOWN },
        { "left",     "dpleft",        DPAD_LEFT },
        { "right",    "dpright",       DPAD_RIGHT },
        { "north",    "y",             NORTH },
        { "south",    "a",             SOUTH },
        { "west",     "x",             WEST },
        { "east",     "b",             EAST },
        { "select",   "back",          SELECT },
        { "start",    "start",         START },
        { "l",        "leftshoulder",  LEFT_SHOULDER },
        { "r",        "rightshoulder", RIGHT_SHOULDER },
        { "l3",       "leftstick",     LEFT_STICK },
        { "r3",       "rightstick",    RIGHT_STICK },
        { "l4",       "paddle2",       LEFT_PADDLE1 },
        { "r4",       "paddle1",       RIGHT_PADDLE1 },
        { "l5",       "paddle4",       LEFT_PADDLE2 },
        { "r5",       "paddle3",       RIGHT_PADDLE2 },
        { "home",     "guide",         MODE },
        { "misc1",    "misc1",         MISC1 },
        { "misc2",    "misc2",         MISC2 },
        { "misc3",    "misc3",         MISC3 },
        { "misc4",    "misc4",         MISC4 },
        { "misc5",    "misc5",         MISC5 },
        { "misc6",    "misc6",         MISC6 },
        { "touchpad", "touchpad",      TOUCHPAD },
    };

    public const int N_BUTTONS = 26;

    private struct TriggerData {
        string id;
        string sdl_name;
        Manette.Axis axis;
    }

    public enum Trigger {
        LEFT, RIGHT;

        public string get_id () {
            return TRIGGER_DATA[this].id;
        }

        public static Trigger? from_id (string str) {
            foreach (var trigger in all ()) {
                if (str == trigger.get_id ())
                    return trigger;
            }

            return null;
        }

        public Manette.Axis get_axis () {
            return TRIGGER_DATA[this].axis;
        }

        public string get_sdl_name () {
            return TRIGGER_DATA[this].sdl_name;
        }

        public static Trigger[] all () {
            return { LEFT, RIGHT };
        }
    }

    private const TriggerData[] TRIGGER_DATA = {
        { "l2", "lefttrigger",  LEFT_TRIGGER },
        { "r2", "righttrigger", RIGHT_TRIGGER },
    };

    public const int N_TRIGGERS = 2;

    private struct StickData {
        string id;
        string x_sdl_name;
        string y_sdl_name;
        Manette.Axis x_axis;
        Manette.Axis y_axis;
        Button button;
    }

    public enum Stick {
        LEFT, RIGHT;

        public string get_id () {
            return STICK_DATA[this].id;
        }

        public static Stick? from_id (string str) {
            foreach (var stick in all ()) {
                if (str.has_prefix (stick.get_id ()))
                    return stick;
            }

            return null;
        }

        public Manette.Axis get_x_axis () {
            return STICK_DATA[this].x_axis;
        }

        public Manette.Axis get_y_axis () {
            return STICK_DATA[this].y_axis;
        }

        public string get_x_sdl_name () {
            return STICK_DATA[this].x_sdl_name;
        }

        public string get_y_sdl_name () {
            return STICK_DATA[this].y_sdl_name;
        }

        public Button get_button () {
            return STICK_DATA[this].button;
        }

        public static Stick[] all () {
            return { LEFT, RIGHT };
        }
    }

    private const StickData[] STICK_DATA = {
        { "left-stick",  "leftx",  "lefty",  LEFT_X,  LEFT_Y,  L3 },
        { "right-stick", "rightx", "righty", RIGHT_X, RIGHT_Y, R3 },
    };

    public const int N_STICKS = 2;

    public string guid { get; construct; }

    public Manette.Device? device { get; private set; }
    public unowned GamepadType gamepad_type { get; set; }
    public string name { get; set; }
    public bool enabled { get; set; }
    public bool supports_rumble { get; private set; }
    public bool supports_mapping { get; private set; }
    public bool swap_select_cancel { get; set; }

    public bool connected {
        get { return device != null; }
    }

    private unowned GamepadType default_type;
    private string default_name;

    public bool modified {
        get {
            if (!connected)
                return false;

            return gamepad_type != default_type || name != default_name;
        }
    }

    private bool[] buttons;
    private double[] triggers;
    private double[] stick_x;
    private double[] stick_y;

    private HashTable<Manette.Button, Button> button_mapping;

    private GenericSet<string> missing_controls;
    private Settings settings;

    public Gamepad (string guid) {
        Object (guid: guid);
    }

    construct {
        button_mapping = new HashTable<Manette.Button, Button> (direct_hash, direct_equal);
        missing_controls = new GenericSet<string> (str_hash, str_equal);

        foreach (var button in Button.all ())
            button_mapping[button.get_button ()] = button;

        buttons = new bool[N_BUTTONS];
        triggers = new double[N_TRIGGERS];
        stick_x = new double[N_STICKS];
        stick_y = new double[N_STICKS];

        settings = new Settings.with_path (
            "app.drey.Highscore.gamepad",
            @"/app/drey/Highscore/gamepad/$guid/"
        );

        settings.bind_with_mapping (
            "type", this, "gamepad-type", DEFAULT,
            (value, variant, user_data) => {
                var registry = GamepadTypeRegistry.get_instance ();
                var str = variant.get_string ();
                var t = registry.from_id (str);

                if (t == null) {
                    critical ("Unknown gamepad type: %s", str);
                    var default = registry.get_default ();
                    value.set_object (default);
                } else {
                    value.set_object (t);
                }

                return true;
            },
            (value, variant_type, user_data) => {
                var t = value.get_object () as GamepadType;

                return t.id;
            },
            null, null
        );

        settings.bind ("swap-select-cancel", this, "swap-select-cancel", DEFAULT);
        settings.bind ("name", this, "name", DEFAULT);
        settings.bind ("enabled", this, "enabled", DEFAULT);

        settings.changed["missing-controls"].connect (update_missing);

        supports_mapping = settings.get_boolean ("supports-mapping");

        notify["gamepad-type"].connect (notify_modified_cb);
        notify["swap-select-cancel"].connect (notify_modified_cb);
        notify["name"].connect (notify_modified_cb);
        notify["enabled"].connect (notify_modified_cb);
        notify["connected"].connect (notify_modified_cb);

        update_missing ();
    }

    private void notify_modified_cb () {
        notify_property ("modified");
    }

    private void update_missing () {
        missing_controls.remove_all ();

        var missing = get_missing_controls ();
        foreach (var control in missing)
            missing_controls.add (control);

        missing_changed ();
    }

    public bool get_button_pressed (Button button) {
        return buttons[button];
    }

    public double get_stick_x (Stick stick) {
        return stick_x[stick];
    }

    public double get_stick_y (Stick stick) {
        return stick_y[stick];
    }

    public double get_trigger_pressure (Trigger trigger) {
        return triggers[trigger];
    }

    public void rumble (double strong_magnitude, double weak_magnitude, uint16 milliseconds) {
        if (!connected)
            return;

        milliseconds = uint16.min (milliseconds, int16.MAX);

        device.rumble (strong_magnitude, weak_magnitude, milliseconds);
    }

    private void button_pressed_cb (Manette.Button button_code) {
        if (!(button_code in button_mapping))
            return;

        var button = button_mapping[button_code];

        if (buttons[button])
            return;

        buttons[button] = true;

        button_pressed (button);
    }

    private void button_released_cb (Manette.Button button_code) {
        if (!(button_code in button_mapping))
            return;

        var button = button_mapping[button_code];

        if (!buttons[button])
            return;

        buttons[button] = false;

        button_released (button);
    }

    private void absolute_axis_cb (Manette.Axis axis, double value) {
        foreach (var trigger in Trigger.all ()) {
            if (axis == trigger.get_axis ()) {
                triggers[trigger] = value;
                trigger_moved (trigger, triggers[trigger]);
                return;
            }
        }

        foreach (var stick in Stick.all ()) {
            if (axis == stick.get_x_axis ()) {
                stick_x[stick] = value;
                stick_moved (stick, stick_x[stick], stick_y[stick]);
                return;
            }

            if (axis == stick.get_y_axis ()) {
                stick_y[stick] = value;
                stick_moved (stick, stick_x[stick], stick_y[stick]);
                return;
            }
        }
    }

    public void reset_type () requires (connected) {
        gamepad_type = default_type;
    }

    public void reset_name () requires (connected) {
        name = default_name;
    }

    public void connect_device (Manette.Device device) {
        assert (guid == device.get_guid ());

        this.device = device;

        supports_mapping = device.supports_mapping ();

        if (settings.get_user_value ("supports-mapping") == null)
            settings.set_boolean ("supports-mapping", device.supports_mapping ());

        bool has_missing = settings.get_user_value ("missing-controls") != null;
        if (supports_mapping != has_missing)
            reset_missing ();

        device.button_pressed.connect (button_pressed_cb);
        device.button_released.connect (button_released_cb);
        device.absolute_axis_changed.connect (absolute_axis_cb);

        default_name = device.get_name ().strip ();

        var registry = GamepadTypeRegistry.get_instance ();
        var device_type = device.get_device_type ();

        default_type = registry.get_for_device_type (device_type);

        if (default_type == null)
            default_type = registry.detect (default_name);

        if (default_type == null)
            default_type = registry.get_default ();

        if (settings.get_user_value ("name") == null)
            settings.set_string ("name", default_name);

        if (settings.get_user_value ("type") == null)
            settings.set_string ("type", default_type.id);

        supports_rumble = device.has_rumble ();

        notify_property ("modified");
        notify_property ("connected");
    }

    public void disconnect_device () {
        device.button_pressed.disconnect (button_pressed_cb);
        device.button_released.disconnect (button_released_cb);
        device.absolute_axis_changed.disconnect (absolute_axis_cb);

        for (int i = 0; i < buttons.length; i++) {
            if (buttons[i]) {
                buttons[i] = false;
                button_released (i);
            }
        }

        foreach (var trigger in Trigger.all ()) {
            triggers[trigger] = 0;
            trigger_moved (trigger, 0);
        }

        foreach (var stick in Stick.all ()) {
            stick_x[stick] = 0;
            stick_y[stick] = 0;
            stick_moved (stick, 0, 0);
        }

        device = null;

        notify_property ("connected");
    }

    public void reset_missing () {
        if (supports_mapping) {
            string[] ids = {};

            GamepadMappingUtils.parse_mapping (this, (id, value) => {
                ids += id;
            });

            var missing = GamepadMappingUtils.get_missing_controls (ids);

            set_missing (missing);
        } else {
            settings.reset ("missing-controls");
        }
    }

    public void set_missing (string[] missing) {
        settings.set_strv ("missing-controls", missing);
    }

    public bool has_control (string control) {
        return !(control in missing_controls);
    }

    public bool has_dpad () {
        if (!has_control ("dpad"))
            return false;

        return gamepad_type.has_dpad ();
    }

    public bool has_button (Button button) {
        if (!has_control (button.get_id ()))
            return false;

        return gamepad_type.has_button (button);
    }

    public bool has_trigger (Trigger trigger) {
        if (!has_control (trigger.get_id ()))
            return false;

        return gamepad_type.has_trigger (trigger);
    }

    public bool has_stick (Stick stick) {
        if (!has_control (stick.get_id ()))
            return false;

        return gamepad_type.has_stick (stick);
    }

    public string[] get_missing_controls () {
        return settings.get_strv ("missing-controls");
    }

    public Button[] get_select_buttons () {
        if (gamepad_type.can_invert_navigation && swap_select_cancel)
            return gamepad_type.get_cancel_buttons ();
        else
            return gamepad_type.get_select_buttons ();
    }

    public Button[] get_cancel_buttons () {
        if (gamepad_type.can_invert_navigation && swap_select_cancel)
            return gamepad_type.get_select_buttons ();
        else
            return gamepad_type.get_cancel_buttons ();
    }

    public uint hash () {
        return str_hash (guid);
    }

    public static bool equal (Gamepad a, Gamepad b) {
        return a == b || a.guid == b.guid;
    }
}
