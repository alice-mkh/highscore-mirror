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

    private static GamepadType xbox_360;
    private static GamepadType xbox_one;
    private static GamepadType eight_bitdo_sn30_pro;
    private static GamepadType eight_bitdo_pro_2;
    private static GamepadType steam_deck;
    private static GamepadType switch_pro;
    private static GamepadType dualshock4;
    private static GamepadType stadia;
    private static GamepadType unknown;

    public string id { get; set; }
    public string name { get; set; }

    public Gamepad.Button select_button {
        get {
            if (east_is_select)
                return EAST;
            else
                return SOUTH;
        }
    }
    public Gamepad.Button cancel_button {
        get {
            if (east_is_select)
                return SOUTH;
            else
                return EAST;
        }
    }

    private string? dpad_name;
    private string? dpad_icon;
    private string[] button_names;
    private string[] button_icons;
    private string[] trigger_names;
    private string[] trigger_icons;
    private string[] stick_names;

    public bool has_digital_triggers { get; set; }
    public bool east_is_select { get; set; }
    public bool left_stick_above_dpad { get; set; }
    public bool right_stick_above_buttons { get; set; }
    public SystemPosition select_position { get; set; default = BOTTOM_LEFT; }
    public SystemPosition start_position { get; set; default = BOTTOM_RIGHT; }
    public SystemPosition home_position { get; set; default = BOTTOM_CENTER; }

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

    public static void init_types () {
        if (unknown != null)
            return;

        xbox_360 = new GamepadTypeXbox (XBOX_360);
        xbox_one = new GamepadTypeXbox (XBOX_ONE);
        eight_bitdo_sn30_pro = new GamepadType8BitDo (SN30_PRO);
        eight_bitdo_pro_2 = new GamepadType8BitDo (PRO_2);
        steam_deck = new GamepadTypeSteamDeck ();
        switch_pro = new GamepadTypeSwitchPro ();
        dualshock4 = new GamepadTypeDualShock4 ();
        stadia = new GamepadTypeStadia ();
        unknown = new GamepadTypeUnknown ();
    }

    public static ListStore list_types () {
        var store = new ListStore (typeof (GamepadType));

        store.append (xbox_360);
        store.append (xbox_one);
        store.append (eight_bitdo_sn30_pro);
        store.append (eight_bitdo_pro_2);
        store.append (steam_deck);
        store.append (switch_pro);
        store.append (dualshock4);
        store.append (stadia);
        store.append (unknown);

        return store;
    }

    public static GamepadType? from_id (string id) {
        var store = list_types ();
        for (uint i = 0; i < store.get_n_items (); i++) {
            var t = store.get_item (i) as GamepadType;

            if (t.id == id)
                return t;
        }

        return null;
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

    protected void add_trigger (Gamepad.Trigger trigger, string name, string? icon_name = null) {
        trigger_names[trigger] = name;

        if (icon_name != null) {
            // TODO: Rename to gamepad-trigger-*
            trigger_icons[trigger] = @"gamepad-button-$icon_name-symbolic";
        }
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

    public static unowned GamepadType? detect (string name) {
        var lower = name.strip ().ascii_down ();

        if (lower.contains ("xbox")) {
            if (lower.contains ("360"))
                return xbox_360;

            if (lower.contains ("one"))
                return xbox_one;

            return xbox_360;
        }

        if (lower.contains ("8bitdo")) {
            if (lower.contains ("pro 2"))
                return eight_bitdo_pro_2;

            return eight_bitdo_sn30_pro;
        }

        if (lower.contains ("nintendo"))
            return switch_pro;

        if (lower.contains ("steam deck"))
            return steam_deck;

        if (lower.contains ("dualshock") ||
            lower.contains ("sony") ||
            lower.contains ("dualsense")) {
            return dualshock4;
        }

        if (lower.contains ("stadia"))
            return stadia;

        return null;
   }

    public static unowned GamepadType get_default () {
        return unknown;
    }

    public static unowned GamepadType? get_for_device_type (Manette.DeviceType device_type) {
        switch (device_type) {
            case STEAM_DECK:
                return steam_deck;
            case GENERIC:
            default:
                return null;
        }
    }
}
