// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/display/notification-popup.ui")]
public class Highscore.NotificationPopup : Adw.Bin {
    private const int TIMEOUT_MS = 3000;
    private const int TIMEOUT_SHORT_MS = 1000;

    public enum Duration {
        DEFAULT,
        SHORT;

        public int get_timeout () {
            switch (this) {
                case DEFAULT:
                    return TIMEOUT_MS;
                case SHORT:
                    return TIMEOUT_SHORT_MS;
                default:
                    assert_not_reached ();
            }
        }
    }

    public signal void clicked ();
    public signal void dismissed ();

    public string icon_name { get; set; }
    public string title { get; set; }
    public string? description { get; set; }
    public bool loading { get; set; }
    public bool auto_dismiss { get; set; default = true; }
    public bool activatable { get; set; default = true; }
    public Duration timeout { get; set; default = DEFAULT; }

    [GtkChild]
    private unowned Gtk.Image icon;
    [GtkChild]
    private unowned Gtk.Button button;

    private uint timeout_id;
    private bool hiding;

    public NotificationPopup (string icon_name, string title, string? description) {
        Object (icon_name: icon_name, title: title, description: description);
    }

    construct {
        notify["icon-name"].connect (update_icon);

        notify["loading"].connect (() => {
            update_icon ();
            update_timer ();
        });

        notify["auto-dismiss"].connect (() => {
            update_timer ();
        });

        notify["activatable"].connect (() => {
            button.sensitive = activatable;
        });

        update_icon ();
    }

    static construct {
        set_css_name ("notification-popup");
    }

    ~NotificationPopup () {
        clear_timer ();
    }

    private void update_timer () {
        if (!auto_dismiss || loading)
            clear_timer ();
        else
            start_timer ();
    }

    private void update_icon () {
        if (loading)
            icon.paintable = new Adw.SpinnerPaintable (icon);
        else
            icon.icon_name = icon_name;
    }

    protected override void unmap () {
        clear_timer ();

        base.unmap ();
    }

    private void start_timer () {
        clear_timer ();

        timeout_id = Timeout.add (timeout.get_timeout (), () => {
            timeout_id = 0;
            hiding = true;

            dismissed ();

            return Source.REMOVE;
        });
    }

    private void clear_timer () {
        if (timeout_id > 0) {
            Source.remove (timeout_id);
            timeout_id = 0;
        }
    }

    [GtkCallback]
    private void clicked_cb () {
        if (!activatable)
            return;

        clear_timer ();
        hiding = true;

        clicked ();
        dismissed ();
    }

    [GtkCallback]
    private void enter_cb (double x, double y) {
        clear_timer ();
    }

    [GtkCallback]
    private void motion_cb (double x, double y) {
        clear_timer ();
    }

    [GtkCallback]
    private void leave_cb () {
        if (!hiding && auto_dismiss && !loading)
            start_timer ();
    }

    [GtkCallback]
    private bool string_is_not_empty (string? str) {
        return str != null && str != "";
    }

    public void start () {
        if (auto_dismiss && !loading)
            start_timer ();
    }
}
