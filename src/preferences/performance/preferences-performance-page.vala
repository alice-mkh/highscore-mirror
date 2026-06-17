// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/performance/preferences-performance-page.ui")]
public class Highscore.PreferencesPerformancePage : Adw.NavigationPage {
    [GtkChild]
    private unowned Adw.PreferencesPage contents;

    construct {
        var platforms = PlatformRegister.get_instance ().get_all_platforms ();

        foreach (var platform in platforms) {
            var group = platform.create_performance_group ();
            if (group == null)
                continue;

            contents.add (group);
        }
    }
}
