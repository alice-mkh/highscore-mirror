// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ResetSwitchRow : Adw.ActionRow, ResetRow {
    public bool active { get; set; }
    public bool modified { get; set; }

    construct {
        add_css_class ("reset");

        var the_switch = new Gtk.Switch () {
            valign = CENTER,
        };

        bind_property ("active", the_switch, "active", SYNC_CREATE | BIDIRECTIONAL);

        add_suffix (the_switch);

        var reset_btn = new Gtk.Button () {
            margin_start = 6,
            icon_name = "edit-undo-symbolic",
            tooltip_text = _("Reset"),
            valign = CENTER,
        };

        reset_btn.add_css_class ("flat");
        reset_btn.add_css_class ("circular");
        reset_btn.clicked.connect (reset_cb);

        bind_property ("modified", reset_btn, "sensitive", SYNC_CREATE);

        add_suffix (reset_btn);

        activatable_widget = the_switch;
    }

    private void reset_cb () {
        reset ();
    }
}
