// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NintendoDsGame : Game {
    private const float SCREEN_HEIGHT = 192;

    public NintendoDsHeader header { get; construct; }

    public NintendoDsGame (File file, Platform platform, string uid, string title, NintendoDsHeader header) {
        Object (file: file, platform: platform, uid: uid, title: title, header: header);
    }

    public float get_screen_gap () {
        return NintendoDsOverrides.get_screen_gap (header.game_code) / SCREEN_HEIGHT;
    }
}
