// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ControlsConfig : Object {
    public string name { get; construct; }
    public Game? game { get; construct; }

    private KeyboardBindings? keyboard_bindings;
    private GamepadBindings? default_gamepad_bindings[GamepadLayout.N_LAYOUTS];
    private HashTable<string, GamepadBindings>? gamepad_bindings;

    private bool loaded_defaults;

    public ControlsConfig (string name, Game? game = null) {
        Object (name: name, game: game);
    }

    construct {
        reload ();
    }

    private void clear () {
        keyboard_bindings = null;
        default_gamepad_bindings = {};
        gamepad_bindings = new HashTable<string, GamepadBindings> (
            str_hash, str_equal
        );
    }

    private void load_defaults () {
        var file = File.new_build_filename (
            Config.DATA_DIR, "controls", @"$name.controls"
        );

        try {
            if (file.query_exists ())
                load_from_file (file);

            loaded_defaults = true;
        } catch (Error e) {
            error ("Invalid default controls for %s: %s", name, e.message);
        }
    }

    private void load_user_controls () {
        try {
            var file = get_user_file (name);

            if (file.query_exists ())
                load_from_file (file);
        } catch (Error e) {
            warning ("Invalid user controls %s: %s", name, e.message);
        }
    }

    private void load_user_game_controls () requires (game != null) {
        try {
            var file = get_user_file_for_game (
                game, name
            );

            if (file.query_exists ())
                load_from_file (file);
        } catch (Error e) {
            warning (
                "Invalid user controls %s for %s: %s",
                name, game.title, e.message
            );
        }
    }

    public void reload () {
        clear ();
        load_defaults ();
        load_user_controls ();

        if (game != null)
            load_user_game_controls ();
    }

    public void load_from_file (File file) throws Error {
        var path = file.peek_path ();
        var keyfile = new KeyFile ();
        keyfile.load_from_file (path, NONE);

        if (keyfile.has_group ("Keyboard"))
            keyboard_bindings = parse_keyboard (keyfile, "Keyboard");

        foreach (var group in keyfile.get_groups ()) {
            if (group.has_prefix ("Gamepad")) {
                string? qualifier = null;

                if (group.length > 8)
                    qualifier = group.substring (8).strip ();

                GamepadLayout? layout = null;

                if (qualifier == null || qualifier == "") {
                    layout = STANDARD;
                } else {
                    layout = GamepadLayout.from_string (qualifier);

                    if (loaded_defaults && layout != null) {
                        throw new BindingError.INVALID_GAMEPAD (
                            "User controls cannot define bindings for gamepad types"
                        );
                    }
                }

                var bindings = parse_gamepad (
                    keyfile,
                    group,
                    layout ?? GamepadLayout.STANDARD,
                    false
                );

                if (layout != null) {
                    if (loaded_defaults) {
                        for (int i = 0; i < default_gamepad_bindings.length; i++) {
                            if (i != GamepadLayout.STANDARD)
                                default_gamepad_bindings[i] = null;
                        }
                    }

                    default_gamepad_bindings[(GamepadLayout) layout] = bindings;
                    continue;
                }

                if (!loaded_defaults) {
                    throw new BindingError.INVALID_GAMEPAD (
                        "Default controls cannot have bindings for specific gamepads"
                    );
                }

                // Interpret qualifier as a gamepad GUID

                gamepad_bindings[qualifier] = bindings;
            }
        }
    }

    private KeyboardBindings parse_keyboard (KeyFile keyfile, string group) throws Error {
        var bindings = new KeyboardBindings ();

        foreach (var key in keyfile.get_keys (group)) {
            var control = keyfile.get_string (group, key);
            var keyboard_key = Keyboard.Key.parse (key);

            if (keyboard_key == NONE)
                warning ("Unknown key: %s", key);
            else
                bindings.bind (keyboard_key, control.strip ());
        }

        return bindings;
    }

    private string get_builtin_layer_name (string layer_id) {
        if (layer_id == "n64-c-buttons")
            return _("C Buttons");

        if (layer_id == "n64-dpad-l")
            return _("Control Pad and L");

        if (layer_id == "psx-dualshock-right-stick")
            return _("Right Stick");

        if (layer_id == "saturn-dpad")
            return _("Directional Pad");

        return layer_id;
    }

    private GamepadBindings parse_gamepad (
        KeyFile keyfile,
        string group,
        GamepadLayout layout,
        bool is_layer
    ) throws Error {
        var bindings = new GamepadBindings ();

        foreach (var key in keyfile.get_keys (group)) {
            var control = keyfile.get_string (group, key);

            if (is_layer && key == "Name")
                continue;

            if (key == "dpad") {
                bindings.bind_dpad (control);
                continue;
            }

            var stick = layout.parse_stick (key);
            if (stick != null) {
                bindings.bind_stick (stick, control);
                continue;
            }

            var button = layout.parse_button (key);
            var trigger = layout.parse_trigger (key);

            if (!is_layer && control.has_prefix ("layer(") && control.has_suffix (")")) {
                var layer_id = control.substring (6, control.length - 7);
                var layer_group = @"Layer $layer_id";

                var layer = parse_gamepad (
                    keyfile, @"Layer $layer_id", layout, true
                );

                string? layer_name = null;

                if (keyfile.has_key (layer_group, "Name"))
                    layer_name = keyfile.get_string (layer_group, "Name");
                else
                    layer_name = get_builtin_layer_name (layer_id);

                if (button != null) {
                    bindings.add_layer_for_button (button, layer_name, layer);
                } else if (trigger != null) {
                    bindings.add_layer_for_trigger (trigger, layer_name, layer);
                } else {
                    throw new BindingError.INVALID_CONTROL (
                        "Invalid control: %s", key
                    );
                }

                continue;
            }

            if (button != null) {
                bindings.bind_button (button, control);
                continue;
            }

            if (trigger != null) {
                bindings.bind_trigger (trigger, control);
                continue;
            }

            throw new BindingError.INVALID_CONTROL (
                "Invalid control: %s", key
            );
        }

        return bindings;
    }

    public KeyboardBindings? get_keyboard_bindings () {
        return keyboard_bindings;
    }

    public GamepadBindings? get_bindings_for_gamepad (Gamepad gamepad) {
        if (gamepad.guid in gamepad_bindings)
            return gamepad_bindings[gamepad.guid];

        return null;
    }

    public GamepadBindings? get_default_gamepad_bindings (GamepadLayout layout) {
        if (default_gamepad_bindings[layout] != null)
            return default_gamepad_bindings[layout];

        return default_gamepad_bindings[GamepadLayout.STANDARD];
    }

    private File get_user_file (string id) {
        return File.new_build_filename (
            Environment.get_user_data_dir (),
            "highscore",
            "controls",
            "global",
            @"$id.controls"
        );
    }

    private File get_user_file_for_game (Game game, string id) {
        return get_user_dir_for_game (game).get_child (@"$id.controls");
    }

    public static File get_user_dir_for_game (Game game) {
        return File.new_build_filename (
            Environment.get_user_data_dir (),
            "highscore",
            "controls",
            game.uid
        );
    }
}
