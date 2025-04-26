// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.KeycapDisplay : Adw.Bin {
    public string key { get; set; }
    public uint keycode { get; set; }

    private Gtk.Label label;

    public KeycapDisplay (string key) {
        uint keycode;

        try {
            keycode = KeyboardUtils.parse_keycode (key);
        } catch (Error e) {
            keycode = 0;
        }

        Object (keycode: keycode);
    }

    public KeycapDisplay.from_keycode (uint keycode) {
        Object (keycode: keycode);
    }

    construct {
        var bin = new MaskBin ();
        child = bin;

        label = new Gtk.Label (null) {
            use_markup = true
        };
        bin.child = label;

        update_label ();

        notify["key"].connect (() => {
            try {
                keycode = KeyboardUtils.parse_keycode (key);
            } catch (Error e) {
                keycode = 0;
            }
        });

        notify["keycode"].connect (update_label);
    }

    static construct {
        set_css_name ("keycap");
    }

    private void update_label () {
        label.label = KeyboardUtils.get_key_label (keycode);
    }
}
