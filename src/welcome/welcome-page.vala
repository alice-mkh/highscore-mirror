// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WelcomePage : Adw.Bin {
    public signal void next_page ();

    public bool block_prev { get; set; }

    static construct {
        install_action (
            "welcome.continue", null,
            (Gtk.WidgetActionActivateFunc) next_page_cb
        );
    }

    private void next_page_cb () {
        next_page ();
    }
}
