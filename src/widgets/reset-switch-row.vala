// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ResetSwitchRow : Adw.ActionRow {
    public signal void reset ();

    public bool active { get; set; }
    public bool modified { get; set; }

    construct {
        add_css_class ("reset");

        var the_switch = new Gtk.Switch () {
            valign = CENTER,
            margin_end = 6,
        };

        bind_property ("active", the_switch, "active", SYNC_CREATE | BIDIRECTIONAL);

        add_suffix (the_switch);

        var separator = new Gtk.Separator (VERTICAL) {
            valign = CENTER,
            height_request = 24,
            margin_start = 6,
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

        activatable_widget = the_switch;
    }
}
