// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/properties/properties-dialog.ui")]
public class Highscore.PropertiesDialog : ResizingDialog {
    public Game game { get; construct; }

    [GtkChild]
    private unowned Adw.NavigationView nav_view;

    public PropertiesDialog (Game game) {
        Object (game: game);
    }

    construct {
        nav_view.push (new PropertiesMainPage (game));
    }

    protected override Adw.NavigationView get_nav_view () {
        return nav_view;
    }
}
