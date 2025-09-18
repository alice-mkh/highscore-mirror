// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.KeycapDisplay : Adw.Bin {
    public string key { get; set; default = ""; }

    private Gtk.Label label;

    public KeycapDisplay (string key) {
        Object (key: key);
    }

    construct {
        var bin = new MaskBin ();
        child = bin;

        label = new Gtk.Label (null) {
            use_markup = true
        };
        bin.child = label;

        notify["key"].connect (() => {
            try {
                uint keyval = KeyboardUtils.parse_keyval (key);

                label.label = KeyboardUtils.get_key_label (keyval);
            } catch (Error e) {
                label.label = "";
            }
        });
    }

    static construct {
        set_css_name ("keycap");
    }
}
