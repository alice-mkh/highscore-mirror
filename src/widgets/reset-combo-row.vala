// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ResetComboRow : Adw.ComboRow, ResetRow, Gtk.Buildable {
    public bool modified { get; set; }

    private Gtk.Button reset_btn;

    construct {
        add_css_class ("reset");

        reset_btn = new Gtk.Button () {
            icon_name = "edit-undo-symbolic",
            tooltip_text = _("Reset"),
            valign = CENTER,
        };

        reset_btn.add_css_class ("flat");
        reset_btn.add_css_class ("circular");
        reset_btn.clicked.connect (reset_cb);

        bind_property ("modified", reset_btn, "sensitive", SYNC_CREATE);

        add_suffix (reset_btn);
    }

    private void add_child (Gtk.Builder builder, Object child, string? type) {
        if ((type == null || type == "suffix") && reset_btn != null && child is Gtk.Widget) {
            var widget = child as Gtk.Widget;

            remove (reset_btn);
            add_suffix (widget);
            add_suffix (reset_btn);

            return;
        }

        base.add_child (builder, child, type);
    }

    private void reset_cb () {
        reset ();
    }
}
