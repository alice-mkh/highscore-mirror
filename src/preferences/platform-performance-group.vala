// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlatformPerformanceGroup : Adw.PreferencesGroup {
    public Platform platform { get; construct; }

    construct {
        title = platform.name;
    }

    public static PlatformPerformanceGroup? create (Platform platform) {
        var type = platform.performance_group_type;

        if (type == Type.NONE)
            return null;

        return Object.new (type, platform: platform) as PlatformPerformanceGroup;
    }
}
