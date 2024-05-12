// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/welcome/welcome-start-page.ui")]
public class Highscore.WelcomeStartPage : WelcomePage {
    [GtkChild]
    private unowned Adw.StatusPage status_page;

    construct {
        status_page.icon_name = Config.APPLICATION_ID;

        block_next = true;
    }

    static construct {
        install_action ("welcome.continue", null, widget => {
            var self = widget as WelcomeStartPage;

            self.next_page ();
        });
    }
}
