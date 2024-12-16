// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/properties/properties-video-page.ui")]
public class Highscore.PropertiesVideoPage : PropertiesPage {
    public bool interframe_blending { get; set; }

    private Settings settings;

    public PropertiesVideoPage (Game game) {
        Object (game: game);
    }

    construct {
        settings = new GameSettings (game).get_common ();

        settings.bind ("interframe-blending", this, "interframe-blending", DEFAULT);
    }
}
