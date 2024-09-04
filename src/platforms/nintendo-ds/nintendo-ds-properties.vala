// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/platforms/nintendo-ds/nintendo-ds-properties.ui")]
public class Highscore.NintendoDs.Properties : PlatformProperties {
    private Settings settings;

    public bool correct_colors { get; set; }

    construct {
        settings = new GameSettings (game).get_platform ();

        settings.bind ("correct-colors", this, "correct-colors", DEFAULT);
    }
}
