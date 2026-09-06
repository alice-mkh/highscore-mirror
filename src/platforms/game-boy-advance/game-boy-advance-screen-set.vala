// This file is part of Highscore. License: GPL-3.0-or-later

internal enum Highscore.GameBoyAdvance.ColorCorrectionMode {
    AGS101,
    ORIGINAL,
    DARK;

    public string get_display_name () {
        switch (this) {
            case AGS101:
                return _("GBA SP 101");
            case ORIGINAL:
                return _("Original");
            case DARK:
                return _("Dark");
            default:
                assert_not_reached ();
        }
    }

    public string to_string () {
        switch (this) {
            case AGS101:
                return "ags101";
            case ORIGINAL:
                return "original";
            case DARK:
                return "dark";
            default:
                assert_not_reached ();
        }
    }

    public static ColorCorrectionMode? from_string (string value) {
        if (value == "ags101")
            return AGS101;

        if (value == "original")
            return ORIGINAL;

        if (value == "dark")
            return DARK;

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
                    value = ORIGINAL;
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

internal class Highscore.GameBoyAdvance.ScreenSet : Highscore.ScreenSet {
    private ColorCorrectionMode color_correction_mode;
    private GameSettings settings;

    public ScreenSet (Mode mode, Game game, Runner? runner, Snapshot? snapshot) {
        Object (mode: mode, game: game, runner: runner, snapshot: snapshot);
    }

    construct {
        settings = game.get_settings ();

        settings.changed["game-boy-advance:color-correction-mode"].connect (
            notify_color_correction_mode_cb
        );

        notify_color_correction_mode_cb ();
    }

    ~ScreenSet () {
        settings.changed["game-boy-advance:color-correction-mode"].disconnect (
            notify_color_correction_mode_cb
        );
    }

    private void notify_color_correction_mode_cb () {
        color_correction_mode = (ColorCorrectionMode) settings.get_enum (
            "color-correction-mode", GAME_BOY_ADVANCE
        );
        filter_changed ();
        filter_platform_changed ();
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-boy-advance/game-boy-advance.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        shader.set_uniform_int ("u_colorCorrectionMode", color_correction_mode);
    }

    public override VideoFilterPlatform get_filter_platform () {
        switch (color_correction_mode) {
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
}
