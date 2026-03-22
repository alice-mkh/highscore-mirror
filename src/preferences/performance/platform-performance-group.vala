// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlatformPerformanceGroup : Adw.PreferencesGroup {
    public Platform platform { get; construct; }

    construct {
        title = platform.get_name (RegionUtils.get_current ());
    }
}
