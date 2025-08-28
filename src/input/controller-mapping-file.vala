// This file is part of Highscore. License: GPL-3.0-or-later

public errordomain Highscore.ControllerMappingError {
    INVALID_CONTROL,
}

public class Highscore.ControllerMappingFile : Object {
    public File file { get; construct; }

    private PlatformKeyboardMapping? keyboard_mapping;
    private PlatformGamepadMapping? default_gamepad_mappings[GamepadType.N_LAYOUT_TYPES];
    private HashTable<string, PlatformGamepadMapping>? gamepad_mappings;

    public ControllerMappingFile (File file) {
        Object (file: file);
    }

    public ControllerMappingFile.default (string controller_type) {
        var file = File.new_build_filename (
            Config.DATA_DIR, "mappings", @"$controller_type.mapping"
        );

        Object (file: file);
    }

    construct {
        var path = file.peek_path ();

        try {
            var keyfile = new KeyFile ();
            keyfile.load_from_file (path, NONE);
            parse (keyfile);
        } catch (Error e) {
            critical ("Invalid mapping %s: %s", path, e.message);
        }
    }

    private void parse (KeyFile keyfile) throws Error {
        if (keyfile.has_group ("Keyboard"))
            keyboard_mapping = parse_keyboard (keyfile, "Keyboard");

        foreach (var group in keyfile.get_groups ()) {
            if (group.has_prefix ("Gamepad")) {
                string? qualifier = null;

                if (group.length > 8)
                    qualifier = group.substring (8).strip ();

                GamepadType.LayoutType? layout_type = null;

                if (qualifier == null || qualifier == "")
                    layout_type = STANDARD;
                else
                    layout_type = GamepadType.LayoutType.from_string (qualifier);

                var mapping = parse_gamepad (
                    keyfile,
                    group,
                    layout_type ?? GamepadType.LayoutType.STANDARD,
                    false
                );

                if (layout_type != null) {
                    default_gamepad_mappings[(GamepadType.LayoutType) layout_type] = mapping;
                    continue;
                }

                // Interpret qualifier as a gamepad GUID

                if (gamepad_mappings == null) {
                    gamepad_mappings = new HashTable<string, PlatformGamepadMapping> (
                        str_hash, str_equal
                    );
                }

                gamepad_mappings[qualifier] = mapping;
            }
        }
    }

    private PlatformKeyboardMapping parse_keyboard (KeyFile keyfile, string group) throws Error {
        var mapping = new PlatformKeyboardMapping ();

        foreach (var key in keyfile.get_keys (group)) {
            var control = keyfile.get_string (group, key);
            uint keycode = KeyboardUtils.parse_keycode (key);

            mapping.map ((int) keycode, control.strip ());
        }

        return mapping;
    }

    private string get_builtin_layer_name (string layer_id) {
        if (layer_id == "n64-c-buttons")
            return _("C Buttons");

        if (layer_id == "n64-dpad-l")
            return _("Control Pad and L");

        if (layer_id == "saturn-dpad")
            return _("Directional Pad");

        return layer_id;
    }

    private PlatformGamepadMapping parse_gamepad (
        KeyFile keyfile,
        string group,
        GamepadType.LayoutType layout_type,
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

            var stick = layout_type.parse_stick (key);
            if (stick != null) {
                mapping.map_stick (stick, control);
                continue;
            }

            var button = layout_type.parse_button (key);
            var trigger = layout_type.parse_trigger (key);

            if (!is_layer && control.has_prefix ("layer(") && control.has_suffix (")")) {
                var layer_id = control.substring (6, control.length - 7);
                var layer_group = @"Layer $layer_id";

                var layer = parse_gamepad (
                    keyfile, @"Layer $layer_id", layout_type, true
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
        if (gamepad_mappings != null && gamepad.guid in gamepad_mappings)
            return gamepad_mappings[gamepad.guid];

        return null;
    }

    public PlatformGamepadMapping? get_default_gamepad_mapping (GamepadType.LayoutType layout) {
        if (default_gamepad_mappings[layout] != null)
            return default_gamepad_mappings[layout];

        return default_gamepad_mappings[GamepadType.LayoutType.STANDARD];
    }
}
