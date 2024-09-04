// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/platforms/game-boy-advance/game-boy-advance-properties.ui")]
public class Highscore.GameBoyAdvance.Properties : PlatformProperties {
    private Settings settings;

    public bool correct_colors { get; set; }
    public bool darken_colors { get; set; }

    construct {
        settings = new GameSettings (game).get_platform ();

        settings.bind ("correct-colors", this, "correct-colors", DEFAULT);
        settings.bind ("darken-colors", this, "darken-colors", DEFAULT);
    }
}
