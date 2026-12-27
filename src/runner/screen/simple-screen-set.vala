// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SimpleScreenSet : ScreenSet {
    public VideoFilterPlatform platform { get; construct; }

    public SimpleScreenSet (Mode mode, VideoFilterPlatform platform) {
        Object (mode: mode, platform: platform);
    }

    public override VideoFilterPlatform get_filter_platform () {
        return platform;
    }
}
