// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.GameBoy.ColorCorrectionMode {
    DMG,
    GAME_BOY_POCKET,
    GAME_BOY_LIGHT;

    public string get_display_name () {
        switch (this) {
            case DMG:
                return _("Game Boy");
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
            case DMG:
                return "dmg";
            case GAME_BOY_POCKET:
                return "pocket";
            case GAME_BOY_LIGHT:
                return "light";
            default:
                assert_not_reached ();
        }
    }

    public static ColorCorrectionMode? from_string (string value) {
        if (value == "dmg")
            return DMG;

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
                    value = DMG;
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
    public const int SGB_WITHOUT_BORDER = 1;

    public const int SGB_SCREEN_WIDTH = 256;
    public const int SGB_SCREEN_HEIGHT = 224;
    public const int SGB_BORDER_WIDTH = 48;
    public const int SGB_BORDER_HEIGHT = 40;

    public Hs.GameBoyModel model { get; set; }
    public bool sgb_border { get; set; }

    private GameSettings game_settings;
    private Settings platform_settings;
    private ColorCorrectionMode color_correction_mode;

    construct {
        notify["model"].connect (() => {
            update_layout ();
            filter_changed ();
            screen_type_changed ();
        });

        notify["sgb-border"].connect (() => {
            update_layout ();
            screen_type_changed ();
        });

        game_settings = new GameSettings (game);

        game_settings.changed["color-correction-mode"].connect (() => {
            color_correction_mode = (ColorCorrectionMode) game_settings.get_enum ("color-correction-mode");
            filter_changed ();
            screen_type_changed ();
        });

        color_correction_mode = (ColorCorrectionMode) game_settings.get_enum ("color-correction-mode");

        platform_settings = game_settings.get_platform ();
        platform_settings.bind ("sgb-border", this, "sgb-border", GET);

        if (snapshot != null) {
            var metadata = snapshot.platform_metadata as SnapshotMetadata;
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

    private void update_layout () {
        if ((model == SUPER_GAME_BOY || model == SUPER_GAME_BOY_2) && !sgb_border)
            layout = new SingleLayout (SGB_WITHOUT_BORDER);
        else
            layout = new SingleLayout (DEFAULT_SCREEN);

        layout_changed (false);
    }

    public override Screen[] get_screens () {
        float small_x = (float) SGB_BORDER_WIDTH / SGB_SCREEN_WIDTH;
        float small_y = (float) SGB_BORDER_HEIGHT / SGB_SCREEN_HEIGHT;
        float small_w = (float) (SGB_SCREEN_WIDTH - SGB_BORDER_WIDTH * 2) / SGB_SCREEN_WIDTH;
        float small_h = (float) (SGB_SCREEN_HEIGHT - SGB_BORDER_HEIGHT * 2) / SGB_SCREEN_HEIGHT;

        var whole_screen  = new Screen (DEFAULT_SCREEN, {{ 0, 0 }, { 1, 1 }});
        var sgb_without_border = new Screen (SGB_WITHOUT_BORDER, {
            { small_x, small_y }, { small_w, small_h }
        });

        return ({ whole_screen, sgb_without_border });
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-boy/game-boy.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        shader.set_uniform_bool ("u_isMonochrome", model == GAME_BOY || model == GAME_BOY_POCKET);
        shader.set_uniform_bool ("u_isGBC", model == GAME_BOY_COLOR);
        shader.set_uniform_bool ("u_isGBA", model == GAME_BOY_ADVANCE);
        shader.set_uniform_int ("u_colorCorrectionMode", color_correction_mode);
    }

    public override ScreenType get_screen_type (Hs.Region region) {
        if (model == SUPER_GAME_BOY || model == SUPER_GAME_BOY_2)
            return new CRTScreenType (region, NES);

        if (model == GAME_BOY_ADVANCE)
            return new LCDScreenType (GAME_BOY_ADVANCE);

        if (model == GAME_BOY_COLOR)
            return new LCDScreenType (GAME_BOY_COLOR);

        switch (color_correction_mode) {
            case DMG:
                return new LCDScreenType (GAME_BOY_DMG);
            case GAME_BOY_POCKET:
                return new LCDScreenType (GAME_BOY_POCKET);
            case GAME_BOY_LIGHT:
                return new LCDScreenType (GAME_BOY_LIGHT);
            default:
                assert_not_reached ();
        }
    }
}
