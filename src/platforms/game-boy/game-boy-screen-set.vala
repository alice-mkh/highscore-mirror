// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.GameBoy.ColorCorrectionMode {
    GAME_BOY_POCKET,
    GAME_BOY_LIGHT;

    public string get_display_name () {
        switch (this) {
            case GAME_BOY_POCKET:
                return _("Game Boy Pocket");
            case GAME_BOY_LIGHT:
                return _("Game Boy Light");
            default:
                assert_not_reached ();
        }
    }

    public string to_string () {
        switch (this) {
            case GAME_BOY_POCKET:
                return "pocket";
            case GAME_BOY_LIGHT:
                return "light";
            default:
                assert_not_reached ();
        }
    }

    public static ColorCorrectionMode? from_string (string value) {
        if (value == "pocket")
            return GAME_BOY_POCKET;

        if (value == "light")
            return GAME_BOY_LIGHT;

        return null;
    }

    public static void bind_settings (
        Settings settings,
        string key,
        Object obj,
        string prop,
        SettingsBindFlags flags
    ) {
        settings.bind_with_mapping (
            key, obj, prop, flags,
            (value, variant, user_data) => {
                var str = variant.get_string ();
                var mode = from_string (str);

                if (mode == null) {
                    critical ("Unknown color correction mode: %s", str);
                    value = GAME_BOY_POCKET;
                } else {
                    value = (ColorCorrectionMode) mode;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                ColorCorrectionMode mode;

                if (value.holds (Type.ENUM))
                    mode = (ColorCorrectionMode) value.get_enum ();
                else if (value.holds (Type.UINT))
                    mode = (ColorCorrectionMode) value.get_uint ();
                else if (value.holds (Type.INT))
                    mode = (ColorCorrectionMode) value.get_int ();
                else
                    return "";

                return mode.to_string ();
            },
            null, null
        );
    }
}

public class Highscore.GameBoy.ScreenSet : Highscore.ScreenSet {
    public Hs.GameBoyModel model { get; set; }

    private GameSettings game_settings;
    private ColorCorrectionMode mgb_color_correction_mode;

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

        game_settings = game.get_settings ();

        game_settings.changed["game-boy:mgb-color-correction-mode"].connect (
            notify_color_correction_mode_cb
        );

        notify_color_correction_mode_cb ();
    }

    ~ScreenSet () {
        game_settings.changed["game-boy:mgb-color-correction-mode"].disconnect (
            notify_color_correction_mode_cb
        );
    }

    private void notify_color_correction_mode_cb () {
        mgb_color_correction_mode = (ColorCorrectionMode) game_settings.get_enum (
            "mgb-color-correction-mode", GAME_BOY
        );
        filter_changed ();
        filter_platform_changed ();
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-boy/game-boy.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        shader.set_uniform_bool ("u_isMGB", model == GAME_BOY_POCKET);
        shader.set_uniform_int ("u_mgbColorCorrectionMode", mgb_color_correction_mode);
    }

    public override VideoFilterPlatform get_filter_platform () {
        if (model == GAME_BOY_POCKET) {
            switch (mgb_color_correction_mode) {
                case GAME_BOY_POCKET:
                    return GAME_BOY_POCKET;
                case GAME_BOY_LIGHT:
                    return GAME_BOY_LIGHT;
                default:
                    assert_not_reached ();
            }
        }

        return GAME_BOY;
    }
}
