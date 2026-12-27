// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoyColor.ScreenSet : Highscore.ScreenSet {
    public Game game { get; construct; }
    public unowned Runner? runner { get; construct; }
    public Snapshot? snapshot { get; construct; }
    public Hs.GameBoyModel model { get; set; }

    private GameBoyAdvance.ColorCorrectionMode gba_color_correction_mode;
    private GameSettings settings;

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

        settings = game.get_settings ();

        settings.changed["game-boy-advance:color-correction-mode"].connect (
            notify_gba_color_correction_mode_cb
        );

        notify_gba_color_correction_mode_cb ();
    }

    ~ScreenSet () {
        settings.changed["game-boy-advance:color-correction-mode"].disconnect (
            notify_gba_color_correction_mode_cb
        );
    }

    private void notify_gba_color_correction_mode_cb () {
        gba_color_correction_mode = (GameBoyAdvance.ColorCorrectionMode) settings.get_enum (
            "color-correction-mode", GAME_BOY_ADVANCE
        );
        filter_changed ();
        filter_platform_changed ();
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-boy-color/game-boy-color.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        shader.set_uniform_bool ("u_isGBA", model == AGB);
        shader.set_uniform_int ("u_gbaColorCorrectionMode", gba_color_correction_mode);
    }

    public override VideoFilterPlatform get_filter_platform () {
        if (model == AGB) {
            switch (gba_color_correction_mode) {
                case AGS101:
                    return GAME_BOY_ADVANCE_AGS101;
                case ORIGINAL:
                    return GAME_BOY_ADVANCE;
                case DARK:
                    return GAME_BOY_ADVANCE_DARK;
                default:
                    assert_not_reached ();
            }
        }

        return GAME_BOY_COLOR;
    }
}
