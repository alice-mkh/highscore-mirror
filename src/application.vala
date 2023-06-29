// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Application : Adw.Application {
    public Application () {
        Object (
            application_id: Config.APPLICATION_ID,
            flags: ApplicationFlags.DEFAULT_FLAGS
        );
    }

    construct {
        ActionEntry[] action_entries = {
            { "about", this.on_about_action },
            { "preferences", this.on_preferences_action },
            { "quit", this.quit }
        };
        this.add_action_entries (action_entries, this);
        this.set_accels_for_action ("app.quit", {"<primary>q"});
    }

    protected override void startup () {
        set_resource_base_path ("/org/gnome/World/Highscore2");

        base.startup ();

        style_manager.color_scheme = PREFER_DARK;
    }

    protected override void activate () {
        base.activate ();

        var win = this.active_window ?? new Highscore.Window (this);

        win.present ();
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
            license_type = Gtk.License.GPL_3_0,
        };

        var register = CoreRegister.get_register ();
        var iterator = register.iterator ();

        while (iterator.next ()) {
            var core = iterator.get ();

            var authors_str = "";

            foreach (var author in core.authors) {
                authors_str += "a";
            }

            about.add_legal_section (
                core.name,
                "This application uses %s by %s".printf (core.name, authors_str),
                Gtk.License.CUSTOM,
                core.license
            );
        }

        about.present ();
    }

    private void on_preferences_action () {
        message ("app.preferences action activated");
    }
}
