// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlatformController : Object {
    public string id { get; construct; }
    public string name { get; construct; }
    public PlatformKeyboardMapping default_keyboard_mapping { get; set; }
    public PlatformGamepadMapping default_gamepad_mapping { get; set; }
    public string touch_overlay_name { get; set; }

    private Control[] controls;
    private HashTable<string, Control> id_to_control;

    public PlatformController (string id, string name) {
        Object (id: id, name: name);

        controls = {};
        id_to_control = new HashTable<string, Control> (str_hash, str_equal);
    }

    public Control? get_control (string id) {
        return id_to_control[id];
    }

    public Control[] list_controls () {
        return controls;
    }

    public void add_control (Control control) requires (!(control.id in id_to_control)) {
        controls += control;
        id_to_control[control.id] = control;
    }
}
