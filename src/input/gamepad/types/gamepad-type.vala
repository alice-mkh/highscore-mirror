// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.GamepadType : Object {
    public enum SystemPosition {
        TOP_LEFT,
        TOP_CENTER,
        TOP_RIGHT,
        BOTTOM_LEFT,
        BOTTOM_CENTER,
        BOTTOM_RIGHT,
        NONE;
    }

    public enum DpadBehavior {
        DEFAULT,
        LOOSE,
        THUMBSTICK,
    }

    public string category_id { get; set; }
    public string category_name { get; set; }

    public string id { get; set; }
    public string name { get; set; }

    public DpadBehavior dpad_behavior { get; set; }
    public bool has_digital_triggers { get; set; }
    public bool east_is_select { get; set; }
    public bool left_stick_above_dpad { get; set; }
    public bool right_stick_above_buttons { get; set; }
    public bool has_sticks { get; set; default = true; }
    public GamepadLayout layout { get; set; default = STANDARD; }
    public SystemPosition select_position { get; set; default = BOTTOM_LEFT; }
    public SystemPosition start_position { get; set; default = BOTTOM_RIGHT; }
    public SystemPosition home_position { get; set; default = BOTTOM_CENTER; }
    public SystemPosition misc1_position { get; set; default = BOTTOM_LEFT; }
    public SystemPosition misc2_position { get; set; default = BOTTOM_RIGHT; }

    private Gamepad.Button[] face_buttons;

    public bool can_invert_navigation {
        get {
            return layout.get_can_invert_navigation ();
        }
    }

    private string? dpad_name;
    private string? dpad_icon;
    private string[] button_names;
    private string[] button_icons;
    private string[] trigger_names;
    private string[] trigger_icons;
    private string[] stick_names;
    private string[] stick_icons;

    construct {
        button_names = {};
        button_icons = {};
        trigger_names = {};
        trigger_icons = {};
        stick_names = {};
        stick_icons = {};
        face_buttons = {};

        foreach (var button in Gamepad.Button.all ()) {
            button_names += null;
            button_icons += null;
        }
        foreach (var trigger in Gamepad.Trigger.all ()) {
            trigger_names += null;
            trigger_icons += null;
        }
        foreach (var stick in Gamepad.Stick.all ()) {
            stick_names += null;
            stick_icons += null;
        }
    }

    protected void set_dpad (string dpad_name) {
        this.dpad_name = dpad_name;
        this.dpad_icon = "gamepad-dpad";

        foreach (var dir in InputDirection.all ()) {
            var button = dir.get_button ();

            button_icons[button] = get_dpad_icon_name (dir);
        }
    }

    protected void add_button (Gamepad.Button button, string name, string? icon_name = null) {
        button_names[button] = name;

        if (icon_name != null)
            button_icons[button] = @"gamepad-button-$icon_name-symbolic";

        if (button == NORTH || button == SOUTH || button == EAST || button == WEST)
            face_buttons += button;
    }

    protected void add_sega_button (
        GamepadLayoutSega.Button button,
        string name,
        string? icon_name = null
    ) {
        add_button (button.get_button (), name, icon_name);
    }

    protected void add_nintendo_64_button (
        GamepadLayoutNintendo64.Button button,
        string name,
        string? icon_name = null
    ) {
        add_button (button.get_button (), name, icon_name);
    }

    protected void add_trigger (Gamepad.Trigger trigger, string name, string? icon_name = null) {
        trigger_names[trigger] = name;

        if (icon_name != null)
            trigger_icons[trigger] = @"gamepad-trigger-$icon_name-symbolic";
        else
            trigger_icons[trigger] = "gamepad-trigger-symbolic";
    }

    protected void add_stick (Gamepad.Stick stick, string name, string? icon_name = null) {
        stick_names[stick] = name;

        if (icon_name != null) {
            stick_icons[stick] = @"gamepad-$icon_name-stick";
            button_icons[stick.get_button ()] = @"gamepad-$icon_name-stick-press-symbolic";
        } else {
            stick_icons[stick] = "gamepad-stick";
            button_icons[stick.get_button ()] = "gamepad-stick-press-symbolic";
        }
    }

    public bool has_button (Gamepad.Button button) {
        if (button == UP || button == DOWN || button == LEFT || button == RIGHT)
            return dpad_name != null;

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

    public string? get_button_id (Gamepad.Button button) {
        return layout.get_button_id (button);
    }

    public string? get_trigger_id (Gamepad.Trigger trigger) {
        return layout.get_trigger_id (trigger);
    }

    public string? get_stick_id (Gamepad.Stick stick) {
        return layout.get_stick_id (stick);
    }

    public string? get_button_name (Gamepad.Button button) {
        var direction = InputDirection.from_button (button);
        if (direction != null) {
            var dir_name = direction.get_display_name ();

            return "%s (%s)".printf (dpad_name, dir_name);
        }

        return button_names[button];
    }

    public string? get_button_display_name (Gamepad.Button button) {
        var direction = InputDirection.from_button (button);
        if (direction != null) {
            var dir_name = direction.get_symbol ();

            return "%s (%s)".printf (dpad_name, dir_name);
        }

        return _("%s Button").printf (button_names[button]);
    }

    public string? get_button_icon_name (Gamepad.Button button) {
        return button_icons[button];
    }

    public string? get_trigger_name (Gamepad.Trigger trigger) {
        return trigger_names[trigger];
    }

    public string? get_trigger_display_name (Gamepad.Trigger trigger) {
        if (has_digital_triggers)
            return _("%s Button").printf (trigger_names[trigger]);
        else
            return _("%s Trigger").printf (trigger_names[trigger]);
    }

    public string? get_trigger_icon_name (Gamepad.Trigger trigger) {
        return trigger_icons[trigger];
    }

    public string? get_dpad_icon_name (InputDirection? dir = null) {
        if (dir != null)
            return @"$dpad_icon-$dir-symbolic";

        return @"$dpad_icon-symbolic";
    }

    public string? get_dpad_name (InputDirection? dir = null) {
        if (dir != null) {
            var dir_name = dir.get_symbol ();

            return "%s (%s)".printf (dpad_name, dir_name);
        }

        return dpad_name;
    }

    public string get_stick_name (Gamepad.Stick stick, InputDirection? dir = null) {
        if (dir != null) {
            var dir_name = dir.get_symbol ();

            return "%s (%s)".printf (stick_names[stick], dir_name);
        }

        return stick_names[stick];
    }

    public string get_stick_icon_name (Gamepad.Stick stick, InputDirection? dir = null) {
        string icon_name = stick_icons[stick];

        if (dir != null)
            return @"$icon_name-$dir-symbolic";

        return @"$icon_name-symbolic";
    }

    public bool get_use_triggers_for_navigation () {
        return layout.get_use_triggers_for_navigation ();
    }

    public Gamepad.Button[] get_select_buttons () {
        switch (layout) {
            case STANDARD:
                if (east_is_select)
                    return { EAST };
                else
                    return { SOUTH };
            case NINTENDO_64:
                return GamepadLayoutNintendo64.get_select_buttons ();
            case SEGA:
                return GamepadLayoutSega.get_select_buttons ();
            default:
                assert_not_reached ();
        }
    }

    public Gamepad.Button[] get_cancel_buttons () {
        switch (layout) {
            case STANDARD:
                if (east_is_select)
                    return { SOUTH };
                else
                    return { EAST };
            case NINTENDO_64:
                return GamepadLayoutNintendo64.get_cancel_buttons ();
            case SEGA:
                return GamepadLayoutSega.get_cancel_buttons ();
            default:
                assert_not_reached ();
        }
    }

    public Gamepad.Button[] get_face_buttons () {
        switch (layout) {
            case STANDARD:
                return face_buttons;
            case NINTENDO_64:
                return GamepadLayoutNintendo64.get_face_buttons ();
            case SEGA:
                return GamepadLayoutSega.get_face_buttons ();
            default:
                assert_not_reached ();
        }
    }

    public static int compare (GamepadType a, GamepadType b) {
        return a.name.collate (b.name);
    }

    public static int compare_category (GamepadType a, GamepadType b) {
        return a.category_name.collate (b.category_name);
    }
}
