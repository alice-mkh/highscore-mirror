// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ResetComboRow : Adw.ComboRow {
    public signal void reset ();

    public bool modified { get; set; }

    construct {
        add_css_class ("reset");

        var separator = new Gtk.Separator (VERTICAL) {
            valign = CENTER,
            height_request = 24,
        };

        add_suffix (separator);

        var reset_btn = new Gtk.Button () {
            icon_name = "edit-undo-symbolic",
            tooltip_text = _("Reset"),
            valign = CENTER,
        };

        reset_btn.clicked.connect (() => reset ());

        reset_btn.add_css_class ("flat");
        bind_property ("modified", reset_btn, "sensitive", SYNC_CREATE);

        add_suffix (reset_btn);
    }
}
