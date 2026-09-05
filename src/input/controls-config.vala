// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ControlsConfig : Object {
    public string id { get; construct; }
    public Game? game { get; construct; }

    private KeyboardBindings? keyboard_bindings;
    private GamepadBindings? default_gamepad_bindings[GamepadLayout.N_LAYOUTS];
    private HashTable<string, GamepadBindings>? gamepad_bindings;

    private int next_layer_id;

    public ControlsConfig (string id, Game? game = null) {
        Object (id: id, game: game);
    }

    construct {
        clear ();
    }

    public void clear () {
        keyboard_bindings = null;
        default_gamepad_bindings = {};
        gamepad_bindings = new HashTable<string, GamepadBindings> (
            str_hash, str_equal
        );
    }

    public void load_defaults () {
        var file = File.new_build_filename (
            Config.DATA_DIR, "controls", @"$id.controls"
        );

        try {
            if (file.query_exists ())
                load_from_file (file, true);
        } catch (Error e) {
            error ("Invalid default controls for %s: %s", id, e.message);
        }
    }

    public void load_user_controls () throws Error {
        var file = get_user_file ();

        if (file.query_exists ())
            load_from_file (file, false);
    }

    public void load_user_game_controls () throws Error requires (game != null) {
        var file = get_user_file_for_game (game);

        if (file.query_exists ())
            load_from_file (file, false);
    }

    public void load_all () {
        load_defaults ();

        try {
            load_user_controls ();
        } catch (Error e) {
            warning ("Invalid user controls %s: %s", id, e.message);
        }

        if (game != null) {
            try {
                load_user_game_controls ();
            } catch (Error e) {
                warning (
                    "Invalid user controls %s for %s: %s",
                    id, game.title, e.message
                );
            }
        }
    }

    public KeyboardBindings? get_keyboard_bindings () {
        return keyboard_bindings;
    }

    public void set_keyboard_bindings (KeyboardBindings? bindings) {
        keyboard_bindings = bindings;
    }

    public GamepadBindings? get_bindings_for_gamepad (Gamepad gamepad) {
        if (gamepad.guid in gamepad_bindings)
            return gamepad_bindings[gamepad.guid];

        return null;
    }

    public void set_bindings_for_gamepad (Gamepad gamepad, GamepadBindings? bindings) {
        if (bindings == null)
            gamepad_bindings.remove (gamepad.guid);
        else
            gamepad_bindings[gamepad.guid] = bindings;
    }

    public GamepadBindings? get_default_gamepad_bindings (GamepadLayout layout) {
        if (default_gamepad_bindings[layout] != null)
            return default_gamepad_bindings[layout];

        return default_gamepad_bindings[GamepadLayout.STANDARD];
    }

    public void set_default_gamepad_bindings (GamepadLayout layout, GamepadBindings? bindings) {
        default_gamepad_bindings[layout] = bindings;
    }

    public bool is_empty () {
        if (keyboard_bindings != null)
            return false;

        foreach (var layout in GamepadLayout.all ()) {
            if (default_gamepad_bindings[layout] != null)
                return false;
        }

        if (gamepad_bindings.size () > 0)
            return false;

        return true;
    }

    public void save_bindings () throws Error {
        File file;

        if (game != null)
            file = get_user_file_for_game (game);
        else
            file = get_user_file ();

        if (is_empty ()) {
            if (file.query_exists ())
                file.delete ();
        } else {
            save_to_file (file);
        }

        if (game != null)
            ControlsWatcher.get_instance ().game_controls_changed (game, id);
        else
            ControlsWatcher.get_instance ().controls_changed (id);
    }

    private void load_from_file (File file, bool is_defaults) throws Error {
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

                    if (unlikely (!is_defaults && layout != null)) {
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
                    if (!is_defaults) {
                        for (int i = 0; i < default_gamepad_bindings.length; i++) {
                            if (i != GamepadLayout.STANDARD)
                                default_gamepad_bindings[i] = null;
                        }
                    }

                    default_gamepad_bindings[(GamepadLayout) layout] = bindings;
                    continue;
                }

                if (unlikely (is_defaults)) {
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

            if (unlikely (keyboard_key == NONE))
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
        var layer_ids = new GenericSet<string> (str_hash, str_equal);

        if (!is_layer && keyfile.has_key (group, "Layers")) {
            foreach (var id in keyfile.get_string_list (group, "Layers"))
                layer_ids.add (id);
        }

        foreach (var key in keyfile.get_keys (group)) {
            var control = keyfile.get_string (group, key);

            if (!is_layer && key == "Layers")
                continue;

            if (is_layer && key == "Name")
                continue;

            if (key == "dpad") {
                bindings.bind (GamepadBinding.for_dpad (), control);
                continue;
            }

            var parts = key.split (":", 2);

            var stick = layout.parse_stick (parts[0]);
            if (stick != null) {
                InputDirection? dir = null;

                if (parts.length > 1) {
                    dir = InputDirection.from_string (parts[1]);

                    if (unlikely (dir == null)) {
                        throw new BindingError.INVALID_CONTROL (
                            "Invalid stick direction: %s", parts[1]
                        );
                    }
                }

                bindings.bind (GamepadBinding.for_stick (stick, dir), control);

                continue;
            }

            if (unlikely (parts.length > 1)) {
                throw new BindingError.INVALID_CONTROL (
                    "Invalid control: %s", key
                );
            }

            var button = layout.parse_button (key);
            var trigger = layout.parse_trigger (key);

            if (!is_layer && control.has_prefix ("layer(") && control.has_suffix (")")) {
                var layer_id = control.substring (6, control.length - 7);
                var layer_group = @"Layer $layer_id";

                var layer = parse_gamepad (
                    keyfile, layer_group, layout, true
                );

                string? layer_name = null;

                if (keyfile.has_key (layer_group, "Name"))
                    layer_name = keyfile.get_string (layer_group, "Name");
                else
                    layer_name = get_builtin_layer_name (layer_id);

                if (button != null)
                    bindings.add_layer_for_button (button, layer_name, layer);
                else if (trigger != null)
                    bindings.add_layer_for_trigger (trigger, layer_name, layer);
                else
                    bindings.add_unbound_layer (layer_name, layer);

                layer_ids.remove (layer_id);

                continue;
            }

            if (button != null) {
                bindings.bind (GamepadBinding.for_button (button), control);
                continue;
            }

            if (trigger != null) {
                bindings.bind (GamepadBinding.for_trigger (trigger), control);
                continue;
            }

            throw new BindingError.INVALID_CONTROL (
                "Invalid control: %s", key
            );
        }

        // Load layers without any control bound to them too
        foreach (var layer_id in layer_ids.get_values ()) {
            var layer_group = @"Layer $layer_id";

            var layer = parse_gamepad (
                keyfile, layer_group, layout, true
            );

            string? layer_name = null;

            if (keyfile.has_key (layer_group, "Name"))
                layer_name = keyfile.get_string (layer_group, "Name");
            else
                layer_name = get_builtin_layer_name (layer_id);

            bindings.add_unbound_layer (layer_name, layer);
        }

        return bindings;
    }

    private void save_to_file (File file) throws Error {
        var keyfile = new KeyFile ();
        next_layer_id = 0;

        if (keyboard_bindings != null)
            write_keyboard (keyfile, "Keyboard", keyboard_bindings);

        foreach (var layout in GamepadLayout.all ()) {
            if (default_gamepad_bindings[layout] == null)
                continue;

            string group;

            if (layout == STANDARD)
                group = "Gamepad";
            else
                group = @"Gamepad $(layout.to_string ())";

            write_gamepad (keyfile, group, layout, default_gamepad_bindings[layout]);
        }

        var gamepad_guids = gamepad_bindings.get_keys ();
        gamepad_guids.sort (strcmp);

        foreach (var guid in gamepad_guids) {
            var group = @"Gamepad $guid";

            write_gamepad (keyfile, group, STANDARD, gamepad_bindings[guid]);
        }

        var parent = file.get_parent ();
        if (!parent.query_exists ())
            parent.make_directory_with_parents ();

        if (file.query_exists ())
            file.@delete ();

        keyfile.save_to_file (file.peek_path ());
    }

    private void write_keyboard (
        KeyFile keyfile,
        string group,
        KeyboardBindings bindings
    ) throws Error {
        foreach (var key in bindings.list_keys ()) {
            var control_name = bindings.get_control (key);

            keyfile.set_string (group, key.get_name (), control_name);
        }
    }

    private void write_gamepad (
        KeyFile keyfile,
        string group,
        GamepadLayout layout,
        GamepadBindings bindings
    ) throws Error {
        foreach (var binding in bindings.list_bindings ()) {
            var control = bindings.get_control (binding);
            string gamepad_control;
            InputDirection? dir = null;

            switch (binding.type) {
                case DPAD:
                    gamepad_control = "dpad";
                    break;
                case BUTTON:
                    gamepad_control = layout.get_button_id (binding.button);
                    break;
                case TRIGGER:
                    gamepad_control = layout.get_trigger_id (binding.trigger);
                    break;
                case STICK:
                    gamepad_control = layout.get_stick_id (binding.stick);
                    dir = binding.direction;
                    break;
                default:
                    assert_not_reached ();
            }

            if (dir != null)
                keyfile.set_string (group, @"$gamepad_control:$dir", control);
            else
                keyfile.set_string (group, gamepad_control, control);
        }

        string[] layer_ids = {};

        foreach (var layer in bindings.list_layers ()) {
            var layer_id = @"layer-$next_layer_id";
            next_layer_id++;

            if (layer.binding != null) {
                var binding = layer.binding;
                string gamepad_control;

                switch (binding.type) {
                    case BUTTON:
                        gamepad_control = layout.get_button_id (binding.button);
                        break;
                    case TRIGGER:
                        gamepad_control = layout.get_trigger_id (binding.trigger);
                        break;
                    case STICK:
                    default:
                        assert_not_reached ();
                }

                keyfile.set_string (group, gamepad_control, @"layer($layer_id)");
            }

            var layer_group = @"Layer $layer_id";

            keyfile.set_string (layer_group, "Name", layer.name);
            write_gamepad (keyfile, layer_group, layout, layer.bindings);

            layer_ids += layer_id;
        }

        if (layer_ids.length > 0)
            keyfile.set_string_list (group, "Layers", layer_ids);
    }

    public struct Layer {
        string name;
        GamepadBindings bindings;
    }

    public bool has_override () {
        if (game != null)
            return get_user_file_for_game (game).query_exists ();

        return get_user_file ().query_exists ();
    }

    private File get_user_file () {
        return File.new_build_filename (
            Environment.get_user_data_dir (),
            "highscore",
            "controls",
            "global",
            @"$id.controls"
        );
    }

    private File get_user_file_for_game (Game game) {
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
