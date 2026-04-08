// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.InputHandler : Object {
    public signal void home_pressed ();
    public signal void rumble_indicators_changed ();
    public signal void pointer_input_changed ();

    public unowned Runner runner { get; construct; }
    public bool paused { get; set; }

    public int n_rumble_indicators { get; private set; }
    public string? touch_overlay_name { get; private set; }
    public int touch_player { get; private set; }
    public bool uses_pointer { get; private set; }

    private Gee.HashSet<Keyboard.Key> pressed_keys;

    private PlatformControllerSet controller_set;

    private bool running;

    private class PlayerData {
        public PlayerInputHandler? handler;
        public string? controller_type;
        public string? frozen_type;
        public bool rumble_enabled;
        public GenericSet<string> disabled_controls;

        public PlayerData () {
            disabled_controls = new GenericSet<string> (str_hash, str_equal);
        }
    }

    private PlayerData player_data[InputDeviceManager.N_PLAYERS];

    private HashTable<Gamepad, PlayerInputHandler> gamepad_handlers;
    private int keyboard_player;
    private int pointer_player;

    private PlayerInputHandler[] needs_rumble_indicator;

    private int freeze_controllers;

    public InputHandler (Runner runner) {
        Object (runner: runner);

        pressed_keys = new Gee.HashSet<Keyboard.Key> ();
        gamepad_handlers = new HashTable<Gamepad, PlayerInputHandler> (
            Gamepad.hash, Gamepad.equal
        );
        keyboard_player = -1;
        pointer_player = -1;
        touch_player = -1;

        for (int i = 0; i < player_data.length; i++)
            player_data[i] = new PlayerData ();

        controller_set = runner.platform.create_controller_set (
            runner.game, RegionUtils.get_current ()
        );

        // We don't refresh controller set when region changes, just assume that
        // the actual controls will stay the same

        var manager = InputDeviceManager.get_instance ();

        manager.device_changed.connect (maybe_refresh_player);

        var watcher = ControlsWatcher.get_instance ();
        watcher.controls_changed.connect (controls_changed_cb);

        if (runner.game != null)
            watcher.game_controls_changed.connect (game_controls_changed_cb);
    }

    ~InputHandler () {
        var manager = InputDeviceManager.get_instance ();

        manager.device_changed.disconnect (maybe_refresh_player);

        var watcher = ControlsWatcher.get_instance ();
        watcher.controls_changed.disconnect (controls_changed_cb);

        if (runner.game != null)
            watcher.game_controls_changed.disconnect (game_controls_changed_cb);
    }

    private void controls_changed_cb (string id) {
        for (int i = 0; i < player_data.length; i++) {
            if (id == player_data[i].controller_type)
                refresh_player (i, true);
        }
    }

    private void game_controls_changed_cb (Game game, string id) {
        if (game == runner.game)
            controls_changed_cb (id);
    }

    private void maybe_refresh_player (uint player) {
        refresh_player (player, false);
    }

    private void refresh_player (uint player, bool force) {
        if (player >= controller_set.n_players)
            return;

        var manager = InputDeviceManager.get_instance ();
        bool pointer = player == 0;

        var type = player_data[player].controller_type;

        switch (manager.get_device_type (player)) {
            case NONE:
                setup_player (player, null, false, pointer, false, null, force);
                break;
            case KEYBOARD:
                setup_player (player, type, true, pointer, false, null, force);
                break;
            case TOUCHSCREEN:
                setup_player (player, type, false, pointer, true, null, force);
                break;
            case GAMEPAD:
                var gamepad = manager.get_gamepad (player);
                setup_player (player, type, false, pointer, false, gamepad, force);
                break;
            default:
                assert_not_reached ();
        }

        update_touch_overlay ();
        update_rumble_indicator ();
        update_uses_pointer ();
    }

    private void setup_player (
        uint player,
        string? type,
        bool keyboard,
        bool pointer,
        bool touch,
        Gamepad? gamepad,
        bool force
    ) {
        var handler = player_data[player].handler;

        if (handler != null) {
            var gamepad_type = gamepad?.gamepad_type;

            if (!force &&
                type == handler.get_controller_type () &&
                keyboard == handler.enable_keyboard &&
                touch == handler.enable_touch &&
                gamepad == handler.gamepad &&
                gamepad_type == handler.gamepad_type) {
                return;
            }

            if (running)
                handler.ensure_released ();

            if (handler.gamepad != null && gamepad_handlers[handler.gamepad] == handler) {
                gamepad_handlers.remove (handler.gamepad);
                disconnect_gamepad (handler.gamepad);
            }

            if (handler.enable_keyboard && keyboard_player == player)
                keyboard_player = -1;

            if (handler.enable_pointer && pointer_player == player)
                pointer_player = -1;

            if (handler.enable_touch && touch_player == player)
                touch_player = -1;
        }

        if (keyboard)
            keyboard_player = (int) player;

        if (pointer)
            pointer_player = (int) player;

        if (touch)
            touch_player = (int) player;

        if (type == null) {
            handler = null;
        } else {
            handler = new PlayerInputHandler (
                this, controller_set, type, player, keyboard, pointer, touch, gamepad
            );

            if (gamepad != null) {
                gamepad_handlers[gamepad] = handler;
                connect_gamepad (handler.gamepad);
            }
        }

        player_data[player].handler = handler;

        if (running && handler != null)
            handler.ensure_pressed ();
    }

    private void connect_gamepad (Gamepad gamepad) {
        gamepad.button_pressed.connect (gamepad_button_pressed_cb);
        gamepad.button_released.connect (gamepad_button_released_cb);
        gamepad.trigger_moved.connect (gamepad_trigger_moved_cb);
        gamepad.stick_moved.connect (gamepad_stick_moved_cb);

        gamepad.notify["gamepad-type"].connect (gamepad_type_changed_cb);
    }

    private void disconnect_gamepad (Gamepad gamepad) {
        gamepad.button_pressed.disconnect (gamepad_button_pressed_cb);
        gamepad.button_released.disconnect (gamepad_button_released_cb);
        gamepad.trigger_moved.disconnect (gamepad_trigger_moved_cb);
        gamepad.stick_moved.disconnect (gamepad_stick_moved_cb);

        gamepad.notify["gamepad-type"].disconnect (gamepad_type_changed_cb);
    }

    private void gamepad_button_pressed_cb (Gamepad gamepad, Gamepad.Button button) {
        if (!running)
            return;

        if (button == HOME) {
            home_pressed ();
            return;
        }

        var handler = gamepad_handlers[gamepad];

        if (handler != null)
            handler.button_pressed (button);
    }

    private void gamepad_button_released_cb (Gamepad gamepad, Gamepad.Button button) {
        if (!running)
            return;

        if (button == HOME)
            return;

        var handler = gamepad_handlers[gamepad];

        if (handler != null)
            handler.button_released (button);
    }

    private void gamepad_trigger_moved_cb (Gamepad gamepad, Gamepad.Trigger trigger, double pressure) {
        if (!running)
            return;

        var handler = gamepad_handlers[gamepad];

        if (handler != null)
            handler.trigger_moved (trigger, pressure);
    }

    private void gamepad_stick_moved_cb (Gamepad gamepad, Gamepad.Stick stick, double x, double y) {
        if (!running)
            return;

        var handler = gamepad_handlers[gamepad];

        if (handler != null)
            handler.stick_moved (stick, x, y);
    }

    private void gamepad_type_changed_cb (Object object, ParamSpec pspec) {
        var gamepad = object as Gamepad;
        var handler = gamepad_handlers[gamepad];
        if (handler == null)
            return;

        maybe_refresh_player (handler.player);
    }

    public bool key_pressed (Keyboard.Key key) {
        /* Prevent key repeat */
        if (key in pressed_keys)
            return Gdk.EVENT_PROPAGATE;

        pressed_keys.add (key);

        if (running && key == ESCAPE) {
            home_pressed ();
            return Gdk.EVENT_STOP;
        }

        if (running && keyboard_player >= 0) {
            var handler = player_data[keyboard_player].handler;
            return handler.key_pressed (key);
        }

        return Gdk.EVENT_PROPAGATE;
    }

    public void key_released (Keyboard.Key key) {
        if (running && keyboard_player >= 0) {
            var handler = player_data[keyboard_player].handler;
            handler.key_released (key);
        }

        pressed_keys.remove (key);
    }

    public void focus_leave () {
        if (running && keyboard_player >= 0) {
            var handler = player_data[keyboard_player].handler;

            foreach (var key in pressed_keys)
                handler.key_released (key);
        }

        pressed_keys.clear ();
    }

    public bool drag_begin (int screen_id, double x, double y) {
        if (!running || pointer_player < 0)
            return Gdk.EVENT_PROPAGATE;

        var handler = player_data[pointer_player].handler;
        return handler.drag_begin (screen_id, x, y);
    }

    public void drag_update (double x, double y) {
        if (!running || pointer_player < 0)
            return;

        var handler = player_data[pointer_player].handler;
        handler.drag_update (x, y);
    }

    public void drag_end () {
        if (!running || pointer_player < 0)
            return;

        var handler = player_data[pointer_player].handler;
        handler.drag_end ();
    }

    public bool get_key_pressed (Keyboard.Key key) {
        return key in pressed_keys;
    }

    public void touch_button_pressed (string element) {
        if (!running || touch_player < 0)
            return;

        if (element == "menu")
            return;

        var handler = player_data[touch_player].handler;
        handler.touch_button_pressed (element);
    }

    public void touch_button_released (string element) {
        if (!running || touch_player < 0)
            return;

        if (element == "menu") {
            home_pressed ();
            return;
        }

        var handler = player_data[touch_player].handler;
        handler.touch_button_released (element);
    }

    public void touch_stick_moved (string element, double x, double y) {
        if (!running || touch_player < 0)
            return;

        var handler = player_data[touch_player].handler;
        handler.touch_stick_moved (element, x, y);
    }

    public void clear_touch_controls () {
        foreach (var data in player_data) {
            if (data.handler != null)
                data.handler.ensure_released ();
        }
    }

    public void start () {
        running = true;

        foreach (var data in player_data) {
            if (data.handler != null)
                data.handler.ensure_pressed ();
        }
    }

    public void set_rumble_enabled (uint player, bool enabled) {
        var data = player_data[player];

        if (data.rumble_enabled == enabled)
            return;

        data.rumble_enabled = enabled;

        if (data.handler == null)
            return;

        if (!enabled)
            data.handler.rumble (0, 0, 0);

        update_rumble_indicator ();
        rumble_indicators_changed ();
    }

    public void rumble (uint player, double strong_magnitude, double weak_magnitude, uint16 milliseconds) {
        var handler = player_data[player].handler;

        if (handler == null)
            return;

        handler.rumble (strong_magnitude, weak_magnitude, milliseconds);

        if (handler in needs_rumble_indicator)
            rumble_indicators_changed ();
    }

    public void stop_rumble () {
        foreach (var data in player_data) {
            if (data.handler == null)
                continue;

            data.handler.rumble (0, 0, 0);
        }

        rumble_indicators_changed ();
    }

    private void update_touch_overlay () {
        if (touch_player == -1) {
            touch_overlay_name = null;
            return;
        }

        var type = player_data[touch_player].controller_type;
        if (type == null) {
            touch_overlay_name = null;
            return;
        }

        var controller = controller_set.get_controller (type);

        if (controller == null) {
            touch_overlay_name = null;
            return;
        }

        touch_overlay_name = controller.touch_overlay_name;
    }

    private void update_rumble_indicator () {
        needs_rumble_indicator = {};

        foreach (var data in player_data) {
            if (data.handler == null)
                continue;

            if (!data.rumble_enabled)
                continue;

            if (data.handler.supports_rumble)
                continue;

            needs_rumble_indicator += data.handler;
        }

        n_rumble_indicators = needs_rumble_indicator.length;
    }

    private void update_uses_pointer () {
        if (pointer_player < 0) {
            uses_pointer = false;
            pointer_input_changed ();
            return;
        }

        var handler = player_data[pointer_player].handler;
        if (handler == null) {
            uses_pointer = false;
            pointer_input_changed ();
            return;
        }

        uses_pointer = handler.uses_pointer;
        pointer_input_changed ();
    }

    public bool handles_screen (int screen_id) {
        if (!uses_pointer)
            return false;

        var handler = player_data[pointer_player].handler;
        return handler.handles_screen (screen_id);
    }

    public void get_rumble_indicator (int i, out double strong_magnitude, out double weak_magnitude) {
        strong_magnitude = needs_rumble_indicator[i].rumble_strong;
        weak_magnitude = needs_rumble_indicator[i].rumble_weak;
    }

    public uint get_max_players () {
        return controller_set.n_players;
    }

    public void freeze_controller_notify () {
        if (freeze_controllers == 0) {
            for (uint p = 0; p < get_max_players (); p++) {
                var data = player_data[p];

                data.frozen_type = data.controller_type;
            }
        }

        freeze_controllers++;
    }

    public string? get_controller_type (uint player) {
        return player_data[player].controller_type;
    }

    public void set_controller_type (uint player, string? type) {
        player_data[player].controller_type = type;

        maybe_refresh_player (player);
    }

    public bool get_control_enabled (uint player, string control) {
        return !(control in player_data[player].disabled_controls);
    }

    public void set_control_enabled (uint player, string control, bool enabled) {
        bool was_enabled = get_control_enabled (player, control);

        if (was_enabled == enabled)
            return;

        var data = player_data[player];

        if (enabled)
            data.disabled_controls.remove (control);
        else
            data.disabled_controls.add (control);

        refresh_player (player, true);
    }

    public void reset_controller (uint player) {
        player_data[player].controller_type = controller_set.default_controller;

        if (freeze_controllers == 0)
            maybe_refresh_player (player);
    }

    public void thaw_controller_notify () {
        freeze_controllers--;

        if (freeze_controllers == 0) {
            for (uint p = 0; p < get_max_players (); p++) {
                var data = player_data[p];

                if (data.controller_type != data.frozen_type)
                    maybe_refresh_player (p);
            }
        }
    }

    public string[] get_disabled_controls (uint player) {
        var data = player_data[player];
        var values = data.disabled_controls.get_values ();

        values.sort (strcmp);

        string[] ret = {};

        foreach (var control in values)
            ret += control;

        return ret;
    }

    public void set_disabled_controls (uint player, string[] controls) {
        var data = player_data[player];

        data.disabled_controls = new GenericSet<string> (str_hash, str_equal);
        foreach (var control in controls)
            data.disabled_controls.add (control);

        refresh_player (player, true);
    }
}
