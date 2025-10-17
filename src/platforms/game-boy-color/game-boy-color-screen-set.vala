// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoyColor.ScreenSet : Highscore.ScreenSet {
    public Hs.GameBoyModel model { get; set; }

    public ScreenSet (Mode mode, Game game, Runner? runner, Snapshot? snapshot) {
        Object (mode: mode, game: game, runner: runner, snapshot: snapshot);
    }

    construct {
        notify["model"].connect (() => {
            filter_changed ();
            filter_platform_changed ();
        });

        if (snapshot != null) {
            var metadata = snapshot.platform_metadata as GameBoy.SnapshotMetadata;
            model = metadata.model;

            if (runner != null) {
                var delegate = runner.delegate as RunnerDelegate;

                delegate.bind_property ("model", this, "model", DEFAULT);
            }
        } else if (runner != null) {
            var delegate = runner.delegate as RunnerDelegate;

            delegate.bind_property ("model", this, "model", SYNC_CREATE);
        }
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-boy-color/game-boy-color.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        shader.set_uniform_bool ("u_isGBA", model == GAME_BOY_ADVANCE);
    }

    public override VideoFilterPlatform get_filter_platform () {
        if (model == GAME_BOY_ADVANCE)
            return GAME_BOY_ADVANCE;

        return GAME_BOY_COLOR;
    }
}
