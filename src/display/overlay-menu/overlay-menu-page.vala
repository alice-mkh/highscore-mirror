// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/display/overlay-menu/overlay-menu-page.ui")]
internal class Highscore.OverlayMenuPage : Adw.Bin {
    public signal void open_submenu (string title, MenuModel submenu, string? special);
    public signal void close ();

    public string select_label { get; set; default = ""; }
    public string cancel_label { get; set; default = _("Back"); }

    public unowned GamepadController? controller { get; construct; }

    static construct {
        set_css_name ("page");
    }

    public virtual void select () {}

    public virtual void cancel () {
        close ();
    }

    public virtual void left_page () {}
    public virtual void right_page () {}

    public virtual void navigate (InputDirection direction) {}

    public virtual void set_platform_addin (OverlayMenuAddin? addin) {}
    public virtual void action_state_changed (string name, Variant state) {}
}
