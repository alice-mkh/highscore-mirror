// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.ControlsWatcher : Object {
    public signal void controls_changed (string id);
    public signal void game_controls_changed (Game game, string id);

    private static ControlsWatcher instance;

    public static ControlsWatcher get_instance () {
        if (unlikely (instance == null))
            instance = new ControlsWatcher ();

        return instance;
    }
}
