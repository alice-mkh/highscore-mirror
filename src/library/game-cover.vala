// This file is part of Highscore. License: GPL-3.0+.

private class Highscore.GameCover : Adw.Bin {
    public Game game { get; set; }

    construct {
        var image = new Gtk.Image.from_icon_name ("game-symbolic");
        image.add_css_class ("empty");

        child = image;
    }

    static construct {
        set_css_name ("game-cover");
    }
}
