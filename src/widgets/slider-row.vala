// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/widgets/slider-row.ui")]
public class Highscore.SliderRow : Adw.PreferencesRow {
    public signal void reset ();

    public string subtitle { get; set; }
    public Gtk.Adjustment adjustment { get; set; }
    public bool show_mark { get; set; }
    public double mark { get; set; }
    public int digits { get; set; }
    public bool show_title { get; set; default = true; }
    public bool show_reset { get; set; }
    public bool modified { get; set; }

    private Gtk.Widget? _slider_prefix;
    public Gtk.Widget? slider_prefix {
        get { return _slider_prefix; }
        set {
            if (slider_prefix == value)
                return;

            if (slider_prefix != null)
                scale_box.remove (slider_prefix);

            _slider_prefix = value;

            if (slider_prefix != null)
                scale_box.prepend (slider_prefix);
        }
    }

    private Gtk.Widget? _slider_suffix;
    public Gtk.Widget? slider_suffix {
        get { return _slider_suffix; }
        set {
            if (slider_suffix == value)
                return;

            if (slider_suffix != null)
                scale_box.remove (slider_suffix);

            _slider_suffix = value;

            if (slider_suffix != null)
                scale_box.append (slider_suffix);
        }
    }

    [GtkChild]
    private unowned Gtk.Box scale_box;
    [GtkChild]
    private unowned Gtk.Scale scale;

    construct {
        notify["show-mark"].connect (update_marks);
        notify["mark"].connect (update_marks);
        notify["show-title"].connect (() => {
            if (show_title)
                add_css_class ("has-title");
            else
                remove_css_class ("has-title");
        });
        notify["show-reset"].connect (() => {
            if (show_title)
                add_css_class ("reset");
            else
                remove_css_class ("reset");
        });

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

    [GtkCallback]
    private void reset_cb () {
        reset ();
    }
}
