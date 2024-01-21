// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/properties-dialog.ui")]
public class Highscore.PropertiesDialog : Adw.Window {
    public Game game { get; construct; }

    public PropertiesDialog (Game game) {
        Object (game: game);
    }
}
