// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.InputDeviceManager : Object {
    public const uint N_PLAYERS = 5;

    public signal void device_changed (uint player);

    public enum DeviceType {
        NONE,
        KEYBOARD,
        TOUCHSCREEN,
        GAMEPAD,
    }

    private struct DeviceData {
        bool automatic;
        DeviceType? type;
        Gamepad? gamepad;

        public string to_string () {
            if (automatic)
                return "auto";

            switch (type) {
                case NONE:
                    return "none";
                case KEYBOARD:
                    return "keyboard";
                case TOUCHSCREEN:
                    return "touchscreen";
                case GAMEPAD:
                    return gamepad.guid;
                default:
                    assert_not_reached ();
            }
        }

        private string get_display_string_do () {
            if (type == null)
                return "";

            switch (type) {
                case NONE:
                    return _("None");
                case KEYBOARD:
                    return _("Keyboard");
                case TOUCHSCREEN:
                    return _("Touchscreen");
                case GAMEPAD:
                    return gamepad.name;
                default:
                    assert_not_reached ();
            }
        }

        public string to_display_string () {
            if (automatic)
                return _("Auto (%s)").printf (get_display_string_do ());

            return get_display_string_do ();
        }
    }

    private static InputDeviceManager instance;

    private Settings settings;
    private DeviceData device_data[N_PLAYERS];

    public bool touch_enabled { get; set; }

    public static InputDeviceManager get_instance () {
        if (unlikely (instance == null))
            instance = new InputDeviceManager ();

        return instance;
    }

    construct {
        settings = new Settings ("app.drey.Highscore");

        settings.bind ("touch-controls", this, "touch-enabled", GET);

        var gamepad_manager = GamepadManager.get_instance ();
        var devices = settings.get_strv ("input-devices");

        for (int i = 0; i < N_PLAYERS; i++) {
            DeviceData data = {};

            if (i >= devices.length || devices[i] == "auto") {
                data.automatic = true;
            } else if (devices[i] == "none") {
                data.type = NONE;
            } else if (devices[i] == "keyboard") {
                data.type = KEYBOARD;
            } else if (devices[i] == "touchscreen") {
                data.type = TOUCHSCREEN;
            } else {
                var gamepad = gamepad_manager.find_gamepad (devices[i]);

                if (gamepad == null) {
                    data.automatic = true;
                } else {
                    data.type = GAMEPAD;
                    data.gamepad = gamepad;
                }
            }

            device_data[i] = data;
        }

        update_touch_cb ();

        notify["touch-enabled"].connect (update_touch_cb);

        uint n = gamepad_manager.gamepads.n_items;
        for (uint i = 0; i < n; i++) {
            var gamepad = gamepad_manager.gamepads.get_item (i) as Gamepad;

            connect_to_gamepad (gamepad);
        }

        gamepad_manager.gamepad_added.connect (connect_to_gamepad);
        gamepad_manager.gamepad_forgotten.connect (disconnect_from_gamepad);
    }

    ~InputDeviceManager () {
        var gamepad_manager = GamepadManager.get_instance ();

        gamepad_manager.gamepad_added.disconnect (connect_to_gamepad);
        gamepad_manager.gamepad_forgotten.disconnect (disconnect_from_gamepad);
    }

    public bool get_automatic (uint player) {
        return device_data[player].automatic;
    }

    public DeviceType get_device_type (uint player) {
        return device_data[player].type;
    }

    public Gamepad? get_gamepad (uint player) {
        return device_data[player].gamepad;
    }

    public string get_display_string (uint player) {
        return device_data[player].to_display_string ();
    }

    public void set_device (uint player, bool automatic, DeviceType? type, Gamepad? gamepad) {
        assert (player < N_PLAYERS);

        if (automatic) {
            assert (type == null);
            assert (gamepad == null);
        } else if (type == GAMEPAD) {
            assert (gamepad != null);
        } else {
            assert (type != null);
            assert (gamepad == null);
        }

        if (type == KEYBOARD || type == TOUCHSCREEN || type == GAMEPAD) {
            for (uint p = 0; p < N_PLAYERS; p++) {
                if (p == player)
                    continue;

                if (get_device_type (p) != type)
                    continue;

                if (get_automatic (p) != automatic)
                    continue;

                if (type != GAMEPAD || gamepad == get_gamepad (p)) {
                    device_data[p] = device_data[player];
                    device_changed (p);
                    break;
                }
            }
        }

        device_data[player] = { automatic, type, gamepad };

        save_settings ();
        refresh_auto ();

        device_changed (player);
    }

    private void save_settings () {
        string[] devices = {};

        foreach (var data in device_data)
            devices += data.to_string ();

        settings.set_strv ("input-devices", devices);
    }

    public void connect_to_gamepad (Gamepad gamepad) {
        gamepad.notify["connected"].connect (refresh_auto);
        gamepad.notify["enabled"].connect (update_enabled);
    }

    public void disconnect_from_gamepad (Gamepad gamepad, uint index) {
        gamepad.notify["connected"].disconnect (refresh_auto);
        gamepad.notify["enabled"].disconnect (update_enabled);

        for (uint p = 0; p < N_PLAYERS; p++) {
            if (get_gamepad (p) == gamepad)
                set_device (p, true, null, null);
        }
    }

    private void refresh_auto () {
        var gamepad_manager = GamepadManager.get_instance ();
        Gamepad[] used_gamepads = {}, available_gamepads = {};
        bool keyboard_available = true;
        bool touchscreen_available = touch_enabled;

        for (uint player = 0; player < N_PLAYERS; player++) {
            if (get_automatic (player))
                continue;

            var type = get_device_type (player);

            if (type == KEYBOARD) {
                keyboard_available = false;
                continue;
            }

            if (type == TOUCHSCREEN) {
                touchscreen_available = false;
                continue;
            }

            if (type == GAMEPAD) {
                used_gamepads += get_gamepad (player);
                continue;
            }
        }

        uint n = gamepad_manager.gamepads.n_items;
        for (uint i = 0; i < n; i++) {
            var gamepad = gamepad_manager.gamepads.get_item (i) as Gamepad;

            if (gamepad.connected && gamepad.enabled && !(gamepad in used_gamepads))
                available_gamepads += gamepad;
        }

        if (available_gamepads.length > 0)
            touchscreen_available = false;

        uint index = 0;
        for (uint player = 0; player < N_PLAYERS; player++) {
            if (!get_automatic (player))
                continue;

            DeviceData data = {};
            data.automatic = true;

            if (touchscreen_available && available_gamepads.length == 0) {
                data.type = TOUCHSCREEN;
                touchscreen_available = false;
            } else if (index < available_gamepads.length) {
                data.type = GAMEPAD;
                data.gamepad = available_gamepads[index];
            } else if (keyboard_available) {
                data.type = KEYBOARD;
                keyboard_available = false;
            } else {
                data.type = NONE;
            }

            var old_data = device_data[player];
            if (data.type != old_data.type || data.gamepad != old_data.gamepad) {
                device_data[player] = data;
                device_changed (player);
            }

            index++;
        }
    }

    private void update_enabled (Object object, ParamSpec pspec) {
        var gamepad = object as Gamepad;

        if (!gamepad.enabled) {
            int player = find_gamepad_player (gamepad);

            if (player >= 0)
                set_device (player, true, null, null);
        }

        refresh_auto ();
    }

    private void update_touch_cb () {
        if (!touch_enabled) {
            int touch_player = find_touch_player ();

            if (touch_player >= 0)
                set_device (touch_player, true, null, null);
        }

        refresh_auto ();
    }

    public int find_keyboard_player () {
        for (int i = 0; i < N_PLAYERS; i++) {
            if (device_data[i].type == KEYBOARD)
                return i;
        }

        return -1;
    }

    public int find_gamepad_player (Gamepad gamepad) {
        for (int i = 0; i < N_PLAYERS; i++) {
            if (device_data[i].gamepad == gamepad)
                return i;
        }

        return -1;
    }

    public int find_touch_player () {
        if (!touch_enabled)
            return -1;

        for (int i = 0; i < N_PLAYERS; i++) {
            if (device_data[i].type == TOUCHSCREEN)
                return i;
        }

        return -1;
    }

    public bool get_prefers_analog_sticks (uint player) {
        var type = get_device_type (player);

        switch (type) {
            case NONE:
            case KEYBOARD:
                return false;
            case TOUCHSCREEN:
                return true;
            case GAMEPAD:
                var pad = get_gamepad (player);
                assert (pad != null);
                return pad.gamepad_type.has_sticks;
            default:
                assert_not_reached ();
        }
    }
}
