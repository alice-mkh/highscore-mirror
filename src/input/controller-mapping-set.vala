// This file is part of Highscore. License: GPL-3.0-or-later

public errordomain Highscore.ControllerMappingError {
    INVALID_CONTROL,
    INVALID_GAMEPAD,
}

public class Highscore.ControllerMappingSet : Object {
    public string name { get; construct; }

    private PlatformKeyboardMapping? keyboard_mapping;
    private PlatformGamepadMapping? default_gamepad_mappings[GamepadLayout.N_LAYOUTS];
    private HashTable<string, PlatformGamepadMapping>? gamepad_mappings;

    private bool loaded_defaults;

    public ControllerMappingSet (string name) {
        Object (name: name);
    }

    construct {
        gamepad_mappings = new HashTable<string, PlatformGamepadMapping> (
            str_hash, str_equal
        );

        load_defaults ();
    }

    public void load_defaults () {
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

    public void reload () {

    }

    public void load_from_file (File file) throws Error {
        var path = file.peek_path ();
        var keyfile = new KeyFile ();
        keyfile.load_from_file (path, NONE);

        if (keyfile.has_group ("Keyboard"))
            keyboard_mapping = parse_keyboard (keyfile, "Keyboard");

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
                        throw new ControllerMappingError.INVALID_GAMEPAD (
                            "User controls cannot define mappings for gamepad types"
                        );
                    }
                }

                var mapping = parse_gamepad (
                    keyfile,
                    group,
                    layout ?? GamepadLayout.STANDARD,
                    false
                );

                if (layout != null) {
                    if (loaded_defaults) {
                        for (int i = 0; i < default_gamepad_mappings.length; i++) {
                            if (i != GamepadLayout.STANDARD)
                                default_gamepad_mappings[i] = null;
                        }
                    }

                    default_gamepad_mappings[(GamepadLayout) layout] = mapping;
                    continue;
                }

                if (!loaded_defaults) {
                    throw new ControllerMappingError.INVALID_GAMEPAD (
                        "Default controls cannot have mappings for specific gamepads"
                    );
                }

                // Interpret qualifier as a gamepad GUID

                gamepad_mappings[qualifier] = mapping;
            }
        }
    }

    private PlatformKeyboardMapping parse_keyboard (KeyFile keyfile, string group) throws Error {
        var mapping = new PlatformKeyboardMapping ();

        foreach (var key in keyfile.get_keys (group)) {
            var control = keyfile.get_string (group, key);
            var keyboard_key = Keyboard.Key.parse (key);

            mapping.map (keyboard_key, control.strip ());
        }

        return mapping;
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

    private PlatformGamepadMapping parse_gamepad (
        KeyFile keyfile,
        string group,
        GamepadLayout layout,
        bool is_layer
    ) throws Error {
        var mapping = new PlatformGamepadMapping ();

        foreach (var key in keyfile.get_keys (group)) {
            var control = keyfile.get_string (group, key);

            if (is_layer && key == "Name")
                continue;

            if (key == "dpad") {
                mapping.map_dpad (control);
                continue;
            }

            var stick = layout.parse_stick (key);
            if (stick != null) {
                mapping.map_stick (stick, control);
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
                    mapping.add_layer_for_button (button, layer_name, layer);
                } else if (trigger != null) {
                    mapping.add_layer_for_trigger (trigger, layer_name, layer);
                } else {
                    throw new ControllerMappingError.INVALID_CONTROL (
                        "Invalid control: %s", key
                    );
                }

                continue;
            }

            if (button != null) {
                mapping.map_button (button, control);
                continue;
            }

            if (trigger != null) {
                mapping.map_trigger (trigger, control);
                continue;
            }

            throw new ControllerMappingError.INVALID_CONTROL (
                "Invalid control: %s", key
            );
        }

        return mapping;
    }

    public PlatformKeyboardMapping? get_keyboard_mapping () {
        return keyboard_mapping;
    }

    public PlatformGamepadMapping? get_mapping_for_gamepad (Gamepad gamepad) {
        if (gamepad.guid in gamepad_mappings)
            return gamepad_mappings[gamepad.guid];

        return null;
    }

    public PlatformGamepadMapping? get_default_gamepad_mapping (GamepadLayout layout) {
        if (default_gamepad_mappings[layout] != null)
            return default_gamepad_mappings[layout];

        return default_gamepad_mappings[GamepadLayout.STANDARD];
    }

    public static File get_user_controls_file (string id) {
        return File.new_build_filename (
            Environment.get_user_data_dir (),
            "highscore",
            "controls",
            "global",
            @"$id.controls"
        );
    }

    public static File get_user_controls_file_for_game (Game game, string id) {
        return File.new_build_filename (
            Environment.get_user_data_dir (),
            "highscore",
            "controls",
            game.uid,
            @"$id.controls"
        );
    }

    public static File get_user_controls_dir_for_game (Game game) {
        return File.new_build_filename (
            Environment.get_user_data_dir (),
            "highscore",
            "controls",
            game.uid
        );
    }
}
