// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.PlatformPerformanceGroup : Adw.PreferencesGroup {
    public Platform platform { get; construct; }

    construct {
        title = platform.name;
    }
}
