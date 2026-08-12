// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ResetComboRow : Adw.ComboRow, Gtk.Buildable {
    public signal void reset ();

    public bool modified { get; set; }

    private Gtk.Widget separator;
    private Gtk.Button reset_btn;

    construct {
        add_css_class ("reset");

        separator = new Gtk.Separator (VERTICAL) {
            valign = CENTER,
            height_request = 24,
            margin_start = 6,
        };

        add_suffix (separator);

        reset_btn = new Gtk.Button () {
            icon_name = "edit-undo-symbolic",
            tooltip_text = _("Reset"),
            valign = CENTER,
        };

        reset_btn.clicked.connect (() => reset ());

        reset_btn.add_css_class ("flat");
        bind_property ("modified", reset_btn, "sensitive", SYNC_CREATE);

        add_suffix (reset_btn);
    }

    private void add_child (Gtk.Builder builder, Object child, string? type) {
        if ((type == null || type == "suffix") && reset_btn != null && child is Gtk.Widget) {
            var widget = child as Gtk.Widget;

            remove (reset_btn);
            remove (separator);

            add_suffix (widget);

            add_suffix (separator);
            add_suffix (reset_btn);

            return;
        }

        base.add_child (builder, child, type);
    }
}
