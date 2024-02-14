// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ScreenSet : Object {
    public const int DEFAULT_SCREEN = 0;

    public signal void layout_changed (bool animate);
    public signal void secondary_layout_changed (bool animate);

    public Game game { get; construct; }

    public ScreenLayout layout { get; set; }
    public ScreenLayout? secondary_layout { get; set; }

    construct {
        layout = new SingleLayout (DEFAULT_SCREEN);
    }

    public virtual Screen[] get_screens () {
        return {
            new Screen (DEFAULT_SCREEN, {{ 0, 0 }, { 1, 1 }})
        };
    }

    public static ScreenSet? create (Game game) {
        var type = game.platform.screen_set_type;

        if (type == Type.NONE && game.platform.parent != null)
            type = game.platform.parent.screen_set_type;

        if (type == Type.NONE)
            return new ScreenSet ();

        return Object.new (type, game: game) as ScreenSet;
    }
}
