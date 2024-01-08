// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NintendoDs.Game : Highscore.Game {
    private const float SCREEN_HEIGHT = 192;

    public Header header { get; construct; }

    public Game (File file, Platform platform, string uid, string title, Header header) {
        Object (file: file, platform: platform, uid: uid, title: title, header: header);
    }

    public float get_screen_gap () {
        return Overrides.get_screen_gap (header.game_code) / SCREEN_HEIGHT;
    }
}
