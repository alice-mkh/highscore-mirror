// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/display/error-page.ui")]
public class Highscore.ErrorPage : Adw.Bin {
    public signal void button_clicked ();
    public signal bool drop (Gdk.FileList list);

    public string title { get; set; }
    public string icon_name { get; set; default = "dialog-error-symbolic"; }
    public string description { get; set; }

    public bool has_button { get; set; }
    public string? button_label { get; set; }
    public string? button_action { get; set; }
    public Variant? button_action_target { get; set; }

    public bool drop_enabled { get; set; }
    public string drop_title { get; set; default = ""; }
    public string drop_icon_name { get; set; default = ""; }

    [GtkCallback]
    private bool drop_cb (Gdk.FileList list) {
        return drop (list);
    }

    [GtkCallback]
    private void button_clicked_cb () {
        button_clicked ();
    }
}
