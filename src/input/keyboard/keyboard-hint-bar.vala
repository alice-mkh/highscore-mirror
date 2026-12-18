// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/input/keyboard/keyboard-hint-bar.ui")]
public class Highscore.KeyboardHintBar : Adw.Bin {
    public signal void select ();
    public signal void cancel ();

    [GtkChild]
    private unowned Gtk.Button select_btn;
    [GtkChild]
    private unowned Gtk.Button cancel_btn;

    private string _select_label = "";
    public string select_label {
        get { return _select_label; }
        set {
            if (select_label == value)
                return;

            _select_label = value;

            select_btn.visible = select_label != "";
        }
    }

    private string _cancel_label = "";
    public string cancel_label {
        get { return _cancel_label; }
        set {
            if (cancel_label == value)
                return;

            _cancel_label = value;

            cancel_btn.visible = cancel_label != "";
        }
    }

    [GtkCallback]
    private void select_click_cb () {
        select ();
    }

    [GtkCallback]
    private void cancel_click_cb () {
        cancel ();
    }
}
