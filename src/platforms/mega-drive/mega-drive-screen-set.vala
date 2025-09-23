// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive.ScreenSet : Highscore.ScreenSet {
    public ScreenSet (Mode mode, Game game, Runner? runner, Snapshot? snapshot) {
        Object (mode: mode, game: game, runner: runner, snapshot: snapshot);
    }

    public override VideoFilterPlatform get_filter_platform () {
        var metadata = game.metadata as Metadata;

        if (metadata.requires_32x)
            return MEGA_DRIVE_32X;

        return MEGA_DRIVE;
    }
}
