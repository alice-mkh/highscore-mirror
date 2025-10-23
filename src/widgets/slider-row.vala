// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/widgets/slider-row.ui")]
public class Highscore.SliderRow : Adw.PreferencesRow {
    public signal void start_drag (Gtk.Widget slider);
    public signal void stop_drag ();

    public string subtitle { get; set; }
    public Gtk.Adjustment adjustment { get; set; }
    public bool show_mark { get; set; }
    public double mark { get; set; }

    private bool dragging;

    [GtkChild]
    private unowned Gtk.Scale scale;

    construct {
        notify["show-mark"].connect (update_marks);
        notify["mark"].connect (update_marks);

        update_marks ();

        scale.notify["css-classes"].connect (update_dragging);
    }

    private void update_marks () {
        scale.clear_marks ();

        if (show_mark)
            scale.add_mark (mark, BOTTOM, null);
    }

    private void update_dragging () {
        bool is_dragging = scale.has_css_class ("dragging");

        if (is_dragging == dragging)
            return;

        dragging = is_dragging;

        if (dragging)
            start_drag (scale);
        else
            stop_drag ();
    }

    [GtkCallback]
    private bool string_is_not_empty (string? str) {
        return str != null && str != "";
    }
}
