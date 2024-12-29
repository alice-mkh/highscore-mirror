// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlatformController : Object {
    public string id { get; construct; }
    public string name { get; construct; }
    public PlatformKeyboardMapping default_keyboard_mapping { get; set; }
    public PlatformGamepadMapping default_gamepad_mapping { get; set; }
    public string touch_overlay_name { get; set; }

    private Control[] controls;
    private HashTable<string, Control> id_to_control;
    private HashTable<int, Control> pointer_controls;

    public PlatformController (string id, string name) {
        Object (id: id, name: name);

        controls = {};
        id_to_control = new HashTable<string, Control> (str_hash, str_equal);
        pointer_controls = new HashTable<int, Control> (direct_hash, direct_equal);
    }

    public Control? get_control (string id) {
        return id_to_control[id];
    }

    public Control[] list_controls () {
        return controls;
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

    public void add_control (Control control) requires (!(control.id in id_to_control)) {
        controls += control;
        id_to_control[control.id] = control;
    }

    public Control get_for_screen (int screen_id) {
        return pointer_controls[screen_id];
    }

    public void set_for_screen (int screen_id, Control control) requires (control.id in id_to_control) {
        pointer_controls[screen_id] = control;
    }
}
