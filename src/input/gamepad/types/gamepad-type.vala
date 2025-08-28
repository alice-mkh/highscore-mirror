// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.GamepadType : Object {
    public enum SystemPosition {
        TOP_LEFT,
        TOP_CENTER,
        TOP_RIGHT,
        BOTTOM_LEFT,
        BOTTOM_CENTER,
        BOTTOM_RIGHT;
    }

    public const int N_LAYOUT_TYPES = 3;

    public enum LayoutType {
        STANDARD,
        SEGA;

        public static LayoutType? from_string (string str) {
            if (str == "standard")
                return STANDARD;

            if (str == "sega")
                return SEGA;

            return null;
        }

        public Gamepad.Button? parse_button (string id) {
            switch (this) {
                case STANDARD:
                    break;

                case SEGA:
                    var sega_button = SegaButton.from_string (id);

                    if (sega_button != null)
                        return sega_button.get_button ();

                    foreach (var btn in SegaButton.all ()) {
                        if (id == btn.get_button ().get_id ())
                            return null;
                    }

                    break;

                default:
                    assert_not_reached ();
            }

            return Gamepad.Button.from_id (id);
        }

        public Gamepad.Trigger? parse_trigger (string id) {
            switch (this) {
                case STANDARD:
                    break;

                case SEGA:
                    var sega_trigger = SegaTrigger.from_string (id);

                    if (sega_trigger != null)
                        return sega_trigger.get_trigger ();

                    foreach (var btn in SegaTrigger.all ()) {
                        // TODO bake -stick into the trigger IDs
                        if (id == btn.get_trigger ().get_id () + "-stick")
                            return null;
                    }

                    break;

                default:
                    assert_not_reached ();
            }

            return Gamepad.Trigger.from_id (id);
        }

        public Gamepad.Stick? parse_stick (string id) {
            return Gamepad.Stick.from_id (id);
        }
    }

    public enum SegaButton {
        A, B, C, X, Y, Z;

        public static SegaButton[] all () {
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

        public static SegaButton? from_string (string str) {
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

    public enum SegaTrigger {
        L, R;

        public static SegaTrigger[] all () {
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

        public static SegaTrigger? from_string (string str) {
            if (str == "l")
                return L;

            if (str == "r")
                return R;

            return null;
        }
    }

    public string id { get; set; }
    public string name { get; set; }

    public bool has_digital_triggers { get; set; }
    public bool east_is_select { get; set; }
    public bool left_stick_above_dpad { get; set; }
    public bool right_stick_above_buttons { get; set; }
    public bool has_sticks { get; set; default = true; }
    public LayoutType layout_type { get; set; default = STANDARD; }
    public SystemPosition select_position { get; set; default = BOTTOM_LEFT; }
    public SystemPosition start_position { get; set; default = BOTTOM_RIGHT; }
    public SystemPosition home_position { get; set; default = BOTTOM_CENTER; }
    public SystemPosition misc1_position { get; set; default = BOTTOM_LEFT; }
    public SystemPosition misc2_position { get; set; default = BOTTOM_RIGHT; }

    public bool can_invert_navigation {
        get {
            return layout_type == STANDARD;
        }
    }

    private string? dpad_name;
    private string? dpad_icon;
    private string[] button_names;
    private string[] button_icons;
    private string[] trigger_names;
    private string[] trigger_icons;
    private string[] stick_names;

    construct {
        button_names = {};
        button_icons = {};
        trigger_names = {};
        trigger_icons = {};
        stick_names = {};

        foreach (var button in Gamepad.Button.all ()) {
            button_names += null;
            button_icons += null;
        }
        foreach (var trigger in Gamepad.Trigger.all ()) {
            trigger_names += null;
            trigger_icons += null;
        }
        foreach (var stick in Gamepad.Stick.all ())
            stick_names += null;
    }

    protected void set_dpad (string dpad_name) {
        this.dpad_name = dpad_name;
        this.dpad_icon = "gamepad-dpad-symbolic";

        foreach (var dir in InputDirection.all ()) {
            var button = dir.get_button ();

            button_names[button] = "%s %s".printf (
                dpad_name, dir.get_display_name ()
            );
            button_icons[button] = @"gamepad-dpad-$dir-symbolic";
        }
    }

    protected void add_button (Gamepad.Button button, string name, string? icon_name = null) {
        button_names[button] = name;

        if (icon_name != null)
            button_icons[button] = @"gamepad-button-$icon_name-symbolic";
    }

    protected void add_sega_button (SegaButton button, string name, string? icon_name = null) {
        add_button (button.get_button (), name, icon_name);
    }

    protected void add_trigger (Gamepad.Trigger trigger, string name, string? icon_name = null) {
        trigger_names[trigger] = name;

        if (icon_name != null)
            trigger_icons[trigger] = @"gamepad-trigger-$icon_name-symbolic";
        else
            trigger_icons[trigger] = "gamepad-trigger-symbolic";
    }

    protected void add_stick (Gamepad.Stick stick, string name) {
        stick_names[stick] = name;

        button_icons[stick.get_button ()] = "gamepad-stick-press-symbolic";
    }

    public bool has_button (Gamepad.Button button) {
        return button_names[button] != null;
    }

    public bool has_trigger (Gamepad.Trigger trigger) {
        return trigger_names[trigger] != null;
    }

    public bool has_stick (Gamepad.Stick stick) {
        return stick_names[stick] != null;
    }

    public bool has_dpad () {
        return dpad_name != null;
    }

    public string? get_button_name (Gamepad.Button button) {
        return button_names[button];
    }

    public string? get_button_icon_name (Gamepad.Button button) {
        return button_icons[button];
    }

    public string? get_trigger_name (Gamepad.Trigger trigger) {
        return trigger_names[trigger];
    }

    public string? get_trigger_icon_name (Gamepad.Trigger trigger) {
        return trigger_icons[trigger];
    }

    public string? get_dpad_icon () {
        return dpad_icon;
    }

    public string? get_dpad_name () {
        return dpad_name;
    }

    public string get_stick_name (Gamepad.Stick stick) {
        return stick_names[stick];
    }

    public string get_stick_icon (Gamepad.Stick stick) {
        return "gamepad-stick-symbolic";
    }

    public string get_stick_icon_for_direction (Gamepad.Stick stick, InputDirection dir) {
        return @"gamepad-stick-$dir-symbolic";
    }

    public bool get_use_triggers_for_navigation () {
        return layout_type == SEGA;
    }

    public Gamepad.Button[] get_select_buttons () {
        switch (layout_type) {
            case STANDARD:
                if (east_is_select)
                    return { EAST };
                else
                    return { SOUTH };
            case SEGA:
                return {
                    SegaButton.A.get_button (),
                    SegaButton.C.get_button ()
                };
            default:
                assert_not_reached ();
        }
    }

    public Gamepad.Button[] get_cancel_buttons () {
        switch (layout_type) {
            case STANDARD:
                if (east_is_select)
                    return { SOUTH };
                else
                    return { EAST };
            case SEGA:
                return {
                    SegaButton.B.get_button ()
                };
            default:
                assert_not_reached ();
        }
    }

    public static int compare (GamepadType a, GamepadType b) {
        return a.name.collate (b.name);
    }
}
