// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/preferences-performance-page.ui")]
public class Highscore.PreferencesPerformancePage : PreferencesPage {
    [GtkChild]
    private unowned Adw.PreferencesPage contents;

    construct {
        var platforms = PlatformRegister.get_register ().get_all_platforms ();
        foreach (var platform in platforms) {
            var group = PlatformPerformanceGroup.create (platform);
            if (group == null)
                continue;

            contents.add (group);
        }
    }
}
