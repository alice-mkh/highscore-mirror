// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PropertiesControlsDialog : Adw.Dialog {
    public Game game { get; construct; }

    public PropertiesControlsDialog (Game game) {
        Object (game: game);
    }

    construct {
        content_width = 900;
        content_height = 700;
        child = new PreferencesControlsPage (game);
    }
}
