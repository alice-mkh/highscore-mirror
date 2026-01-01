// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/widgets/slider-row.ui")]
public class Highscore.SliderRow : Adw.PreferencesRow {
    public string subtitle { get; set; }
    public Gtk.Adjustment adjustment { get; set; }
    public bool show_mark { get; set; }
    public double mark { get; set; }
    public int digits { get; set; }

    [GtkChild]
    private unowned Gtk.Scale scale;

    construct {
        notify["show-mark"].connect (update_marks);
        notify["mark"].connect (update_marks);

        update_marks ();
    }

    private void update_marks () {
        scale.clear_marks ();

        if (show_mark)
            scale.add_mark (mark, BOTTOM, null);
    }

    [GtkCallback]
    private bool string_is_not_empty (string? str) {
        return str != null && str != "";
    }
}
