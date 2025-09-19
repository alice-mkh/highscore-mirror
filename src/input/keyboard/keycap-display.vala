// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.KeycapDisplay : Adw.Bin {
    public Keyboard.Key key { get; set; }

    private Gtk.Label label;

    public KeycapDisplay (Keyboard.Key key) {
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
            label.label = KeyboardUtils.get_key_label (key);
        });
    }

    static construct {
        set_css_name ("keycap");
    }
}
