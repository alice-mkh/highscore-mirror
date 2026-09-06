// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.AtariLynx.ScreenSet : Highscore.ScreenSet {
    private Rotation rotation;

    public ScreenSet (Mode mode, Game game, Runner? runner, Snapshot? snapshot) {
        Object (mode: mode, game: game, runner: runner, snapshot: snapshot);
    }

    construct {
        var metadata = game.metadata as Metadata;

        rotation = metadata.rotation;

        switch (rotation) {
            case NONE:
                layout = new SingleLayout (DEFAULT_SCREEN);
                break;
            case LEFT:
                layout = new SingleLayout (DEFAULT_SCREEN, 90_DEG);
                break;
            case RIGHT:
                layout = new SingleLayout (DEFAULT_SCREEN, 270_DEG);
                break;
            default:
                assert_not_reached ();
        }
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/atari-lynx/atari-lynx.glsl";
    }

    public override string? get_effective_touch_overlay_name (string? name) {
        if (name == "atari-lynx" && rotation != NONE)
            return "atari-lynx-portrait";

        return name;
    }
}
