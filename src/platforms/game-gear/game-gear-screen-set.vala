// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GameGear.ScreenSet : Highscore.ScreenSet {
    public ScreenSet (Mode mode, Game game, Runner? runner, Snapshot? snapshot) {
        Object (mode: mode, game: game, runner: runner, snapshot: snapshot);
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-gear/game-gear.glsl";
    }
}
