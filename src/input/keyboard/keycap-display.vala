// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.KeycapDisplay : Adw.Bin {
    private Keyboard.Key _key;
    public Keyboard.Key key {
        get { return _key; }
        set {
            if (key == value)
                return;

            _key = value;

            label.label = KeyboardUtils.get_key_label (key);
        }
    }

    public bool mask { get; set; }

    private Gtk.Label label;

    public KeycapDisplay (Keyboard.Key key) {
        Object (key: key);
    }

    construct {
        label = new Gtk.Label (null) {
            use_markup = true
        };

        notify["mask"].connect (rebuild);

        rebuild ();
    }

    private void rebuild () {
        child = null;

        if (mask) {
            child = new MaskBin () {
                child = label,
            };
        } else {
            child = label;
        }

        WidgetUtils.toggle_css_class (this, "mask", mask);
    }

    static construct {
        set_css_name ("keycap");
    }
}
