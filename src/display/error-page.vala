// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ErrorPage : Adw.Bin {
    private Adw.StatusPage status_page;

    public string title { get; set; }
    public string icon_name { get; set; default = "dialog-error-symbolic"; }
    public string description { get; set; }

    public bool has_button { get; set; }
    public string? button_label { get; set; }
    public string? button_action { get; set; }
    public Variant? button_action_target { get; set; }

    construct {
        status_page = new Adw.StatusPage ();

        bind_property ("title", status_page, "title", SYNC_CREATE);
        bind_property ("icon-name", status_page, "icon-name", SYNC_CREATE);
        bind_property ("description", status_page, "description", SYNC_CREATE);

        var button = new Gtk.Button () {
            halign = CENTER,
            can_shrink = true,
            use_underline = true,
        };
        button.add_css_class ("pill");
        button.add_css_class ("suggested-action");

        bind_property ("has-button", button, "visible", SYNC_CREATE);
        bind_property ("button-label", button, "label", SYNC_CREATE);
        bind_property ("button-action", button, "action-name", SYNC_CREATE);
        bind_property ("button-action-target", button, "action-target", SYNC_CREATE);

        status_page.child = button;

        child = status_page;
    }
}
