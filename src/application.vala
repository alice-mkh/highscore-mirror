// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Application : Adw.Application {
    public Application () {
        Object (
            application_id: Config.APPLICATION_ID,
            flags: ApplicationFlags.HANDLES_OPEN
        );
    }

    construct {
        ActionEntry[] action_entries = {
            { "about", on_about_action },
            { "preferences", on_preferences_action },
            { "quit", quit }
        };
        add_action_entries (action_entries, this);
        set_accels_for_action ("app.quit", {"<primary>q"});
    }

    protected override void startup () {
        set_resource_base_path ("/org/gnome/World/Highscore2");

        base.startup ();

        style_manager.color_scheme = PREFER_DARK;
    }

    protected override void activate () {
        base.activate ();

        var win = active_window ?? new Highscore.Window (this);

        win.present ();
    }

    protected override void open (File[] files, string hint) {
        var win = active_window ?? new Highscore.Window (this);

        if (files.length == 0)
            return;

        var hs_win = win as Window;

        hs_win.run_game.begin (files[0], win.present);
    }

    private Gtk.License spdx_to_license (string spdx) {
        if (spdx == "GPL-2.0-or-later")
            return GPL_2_0;
        if (spdx == "GPL-3.0-or-later")
            return GPL_3_0;
        if (spdx == "LGPL-2.1-or-later")
            return GPL_2_0;
        if (spdx == "LGPL-3.0-or-later")
            return GPL_3_0;
        if (spdx == "LGPL-3.0-or-later")
            return GPL_3_0;
        if (spdx == "MIT")
            return MIT_X11;
        if (spdx == "Artistic-2.0")
            return ARTISTIC;
        if (spdx == "GPL-2.0-only")
            return GPL_2_0_ONLY;
        if (spdx == "GPL-3.0-only")
            return GPL_3_0_ONLY;
        if (spdx == "LGPL-2.1-only")
            return LGPL_2_1_ONLY;
        if (spdx == "LGPL-3.0-only")
            return LGPL_3_0_ONLY;
        if (spdx == "AGPL-3.0-or-later")
            return AGPL_3_0;
        if (spdx == "AGPL-3.0-only")
            return AGPL_3_0_ONLY;
        if (spdx == "BSD-3-Clause")
            return BSD_3;
        if (spdx == "Apache-2.0")
            return APACHE_2_0;
        if (spdx == "MPL-2.0")
            return MPL_2_0;

        warning ("Unknown license: %s", spdx);
        return UNKNOWN;
    }

    private void on_about_action () {
        string[] developers = { "Alice" };
        var about = new Adw.AboutWindow () {
            transient_for = this.active_window,
            application_name = "highscore",
            application_icon = Config.APPLICATION_ID,
            developer_name = "Alice",
            version = "0.1.0",
            developers = developers,
            copyright = "© 2023 Alice",
            license_type = GPL_3_0,
        };

        var cores = CoreRegister.get_register ().get_registrars ();

        foreach (var core in cores) {
            about.add_legal_section (
                core.name,
                string.joinv ("\n", core.copyright),
                spdx_to_license (core.license),
                null
            );
        }

        about.present ();
    }

    private void on_preferences_action () {
        new PreferencesWindow (active_window).present ();
    }
}
