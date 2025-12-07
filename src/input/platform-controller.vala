// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlatformController : Object {
    public string id { get; construct; }
    public string name { get; construct; }
    public string? icon_name { get; construct; }
    public string? touch_overlay_name { get; set; }
    public string? mapping_name { get; set; }

    private ControlSection[] sections;
    private HashTable<string, ControlSection> id_to_section;
    private HashTable<string, ControlSection> control_id_to_section;
    private HashTable<int, Control> pointer_controls;

    public PlatformController (string id, string name, string? icon_name = null) {
        Object (id: id, name: name, icon_name: icon_name);

        sections = {};
        id_to_section = new HashTable<string, ControlSection> (str_hash, str_equal);
        control_id_to_section = new HashTable<string, ControlSection> (str_hash, str_equal);
        pointer_controls = new HashTable<int, Control> (direct_hash, direct_equal);

        touch_overlay_name = id;
        mapping_name = id;
    }

    public void add_section (string id) requires (!(id in id_to_section)) {
        var section = new ControlSection (this, id);
        sections += section;
        id_to_section[id] = section;
    }

    public void add_sections (...) {
        var l = va_list ();

        while (true) {
            string? id = l.arg ();
            if (id == null)
                break;

            add_section (id);
        }
    }

    public Control? get_control (string id) {
        var section = control_id_to_section[id];

        return section?.get_control (id);
    }

    public ControlSection[] list_sections () {
        return sections;
    }

    public int[] list_screens () {
        var ret = new GenericArray<int> (pointer_controls.size ());

        foreach (int screen in pointer_controls.get_keys ())
            ret.add (screen);

        ret.sort ((a, b) => {
            if (a < b)
                return -1;
            if (a > b)
                return 1;
            return 0;
        });

        return ret.steal ();
    }

    public void add_control (string section_id, Control control) requires (get_control (control.id) == null) {
        var section = id_to_section[section_id];
        assert (section != null);

        control_id_to_section[control.id] = section;
        section.add_control (control);
    }

    public Control get_for_screen (int screen_id) {
        return pointer_controls[screen_id];
    }

    public void set_for_screen (int screen_id, Control control) requires (get_control (control.id) != null) {
        pointer_controls[screen_id] = control;
    }

    private ControllerMappingSet get_mapping_set (Game? game) {
        var mapping_set = new ControllerMappingSet (mapping_name);

        try {
            var file = ControllerMappingSet.get_user_controls_file (mapping_name);

            if (file.query_exists ())
                mapping_set.load_from_file (file);
        } catch (Error e) {
            warning ("Invalid user controls %s: %s", mapping_name, e.message);
        }

        if (game != null) {
            try {
                var file = ControllerMappingSet.get_user_controls_file_for_game (
                    game, mapping_name
                );

                if (file.query_exists ())
                    mapping_set.load_from_file (file);
            } catch (Error e) {
                warning (
                    "Invalid user mapping %s for %s: %s",
                    mapping_name, game.title, e.message
                );
            }
        }

        return mapping_set;
    }

    public PlatformGamepadMapping get_gamepad_mapping (Game? game, Gamepad gamepad) {
        var mapping_set = get_mapping_set (game);

        var mapping = mapping_set.get_mapping_for_gamepad (gamepad);
        if (mapping != null)
            return mapping;

        var default_mapping = mapping_set.get_default_gamepad_mapping (
            gamepad.gamepad_type.layout
        );

        return default_mapping;
    }

    public PlatformKeyboardMapping get_keyboard_mapping (Game? game) {
        var mapping_set = get_mapping_set (game);

        return mapping_set.get_keyboard_mapping ();
    }
}
