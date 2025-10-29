// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.KeycapDisplay : Adw.Bin {
    public Keyboard.Key key { get; set; }
    public bool mask { get; set; }

    private Gtk.Label label;

    public KeycapDisplay (Keyboard.Key key) {
        Object (key: key);
    }

    construct {
        label = new Gtk.Label (null) {
            use_markup = true
        };

        notify["key"].connect (() => {
            label.label = KeyboardUtils.get_key_label (key);
        });

        notify["mask"].connect (rebuild);

        rebuild ();
    }

    private void rebuild () {
        child = null;

        if (mask) {
            child = new MaskBin () {
                child = label,
            };

            add_css_class ("mask");
        } else {
            child = label;

            remove_css_class ("mask");
        }
    }

    static construct {
        set_css_name ("keycap");
    }
}
