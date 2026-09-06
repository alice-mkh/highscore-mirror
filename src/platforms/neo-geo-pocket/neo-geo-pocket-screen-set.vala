// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.NeoGeoPocket.ScreenSet : Highscore.ScreenSet {
    public ScreenSet (Mode mode, Game game, Runner? runner, Snapshot? snapshot) {
        Object (mode: mode, game: game, runner: runner, snapshot: snapshot);
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/neo-geo-pocket/neo-geo-pocket.glsl";
    }
}
