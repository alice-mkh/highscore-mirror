// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/video/lcd-settings-page.ui")]
public class Highscore.LCDSettingsPage : Adw.NavigationPage {
    public Settings settings { get; construct; }
    public bool show_use_default { get; construct; }

    public bool blur { get; set; }

    public bool use_defaults { get; set; }

    public LCDSettingsPage (Settings settings, bool show_use_default) {
        Object (settings: settings, show_use_default: show_use_default);
    }

    construct {
        settings.bind ("lcd-blur",       this, "blur",       DEFAULT);

        if (show_use_default)
            settings.bind ("lcd-defaults", this, "use-defaults", DEFAULT);

        notify["blur"].connect (update);

        update ();
    }

    static construct {
        install_action ("filter.reset", null, widget => {
            var self = widget as LCDSettingsPage;

            self.settings.reset ("lcd-blur");
        });
    }

    private void update () {
        action_set_enabled (
            "filter.reset",
            settings.get_user_value ("lcd-blur") != null
        );
    }
}
