// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/performance/preferences-performance-page.ui")]
public class Highscore.PreferencesPerformancePage : Adw.NavigationPage {
    [GtkChild]
    private unowned Adw.PreferencesPage contents;

    private Settings settings;

    construct {
        settings = new Settings ("app.drey.Highscore");

        settings.changed["region"].connect (reload);

        reload ();
    }

    private void clear () {
        while (contents.get_group (0) != null)
            contents.remove (contents.get_group (0));
    }

    private void reload () {
        clear ();

        var platforms = PlatformRegister.get_instance ().get_all_platforms (
            RegionUtils.get_current ()
        );

        foreach (var platform in platforms) {
            var group = platform.create_performance_group ();
            if (group == null)
                continue;

            contents.add (group);
        }
    }
}
