// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.GameBoyAdvance.ColorCorrectionMode {
    ORIGINAL,
    DARK,
    AGS101;

    public string get_display_name () {
        switch (this) {
            case ORIGINAL:
                return _("Original");
            case DARK:
                return _("Dark");
            case AGS101:
                return _("GBA SP");
            default:
                assert_not_reached ();
        }
    }

    public string to_string () {
        switch (this) {
            case ORIGINAL:
                return "original";
            case DARK:
                return "dark";
            case AGS101:
                return "ags101";
            default:
                assert_not_reached ();
        }
    }

    public static ColorCorrectionMode? from_string (string value) {
        if (value == "original")
            return ORIGINAL;

        if (value == "dark")
            return DARK;

        if (value == "ags101")
            return AGS101;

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

public class Highscore.GameBoyAdvance.ScreenSet : Highscore.ScreenSet {
    private ColorCorrectionMode color_correction_mode;
    private GameSettings settings;

    construct {
        settings = new GameSettings (game);

        settings.changed.connect (key => {
            if (key != "color-correction-mode")
                return;

            color_correction_mode = (ColorCorrectionMode) settings.get_enum ("color-correction-mode");
            filter_changed ();
            screen_type_changed ();
        });

        color_correction_mode = (ColorCorrectionMode) settings.get_enum ("color-correction-mode");
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-boy-advance/game-boy-advance.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        shader.set_uniform_int ("u_colorCorrectionMode", color_correction_mode);
    }

    public override ScreenType get_screen_type (Hs.Region region) {
        switch (color_correction_mode) {
            case ORIGINAL:
                return new LCDScreenType (GAME_BOY_ADVANCE);
            case DARK:
                return new LCDScreenType (GAME_BOY_ADVANCE_DARK);
            case AGS101:
                return new LCDScreenType (GAME_BOY_ADVANCE_AGS101);
            default:
                assert_not_reached ();
        }
    }
}
