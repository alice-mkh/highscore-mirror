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
    public const int[] SOURCE_PALETTE = {
        0xFFFFFF, 0xC6C6C6, 0x848484, 0x424242,
        0xFF0000, 0xC60000, 0x840000, 0x420000,
        0x00FF00, 0x00C600, 0x008400, 0x004200,
    };

    public const int SGB_WITH_BORDER = 1;
    public const int SGB_WITHOUT_BORDER = 2;

    public const int SGB_SCREEN_WIDTH = 256;
    public const int SGB_SCREEN_HEIGHT = 224;
    public const int SGB_BORDER_WIDTH = 48;
    public const int SGB_BORDER_HEIGHT = 40;

    private const float SGB_ASPECT_RATIO = 256.0f / 224.0f * 8.0f / 7.0f;

    public string palette { get; set; }
    public Hs.GameBoyModel model { get; set; }
    public bool sgb_border { get; set; }

    private GameSettings game_settings;
    private Settings platform_settings;
    private ColorCorrectionMode color_correction_mode;
    private Graphene.Vec3 shader_colors[12];

    private CustomPalette custom_palette;

    construct {
        notify["palette"].connect (() => {
            if (custom_palette != null) {
                custom_palette.changed.disconnect (palette_changed);
                custom_palette.removed.disconnect (palette_removed);
            }

            custom_palette = CustomPaletteManager.get_instance ().get_palette (palette);

            if (custom_palette != null) {
                custom_palette.changed.connect (palette_changed);
                custom_palette.removed.connect (palette_removed);
            }

            palette_changed ();
            screen_type_changed ();
        });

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
        platform_settings.bind ("palette", this, "palette", DEFAULT);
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

    ~ScreenSet () {
        if (custom_palette != null) {
            custom_palette.changed.disconnect (palette_changed);
            custom_palette.removed.disconnect (palette_removed);
        }
    }

    private void palette_changed () {
        var colors = Palette.get_colors (game, palette);

        for (int i = 0; i < colors.length; i++) {
            var vec = ColorUtils.rgb_to_vec3 (colors[i]);

            shader_colors[i] = vec;

            if (colors.length == 4) {
                shader_colors[i + 4] = vec;
                shader_colors[i + 8] = vec;
            }
        }

        filter_changed ();
    }

    private void palette_removed () {
        var metadata = game.metadata as Metadata;
        palette = metadata.get_default_palette ();
    }

    private void update_layout () {
        if (model == SUPER_GAME_BOY || model == SUPER_GAME_BOY_2) {
            layout = new SingleLayout (
                sgb_border ? SGB_WITH_BORDER : SGB_WITHOUT_BORDER
            );
        } else {
            layout = new SingleLayout (DEFAULT_SCREEN);
        }

        layout_changed (false);
    }

    public override Screen[] get_screens () {
        float small_x = (float) SGB_BORDER_WIDTH / SGB_SCREEN_WIDTH;
        float small_y = (float) SGB_BORDER_HEIGHT / SGB_SCREEN_HEIGHT;
        float small_w = (float) (SGB_SCREEN_WIDTH - SGB_BORDER_WIDTH * 2) / SGB_SCREEN_WIDTH;
        float small_h = (float) (SGB_SCREEN_HEIGHT - SGB_BORDER_HEIGHT * 2) / SGB_SCREEN_HEIGHT;

        var whole_screen  = new Screen (DEFAULT_SCREEN, {{ 0, 0 }, { 1, 1 }});
        var sgb_with_border = new Screen (
            SGB_WITH_BORDER, {{ 0, 0 }, { 1, 1 }}, SGB_ASPECT_RATIO
        );
        var sgb_without_border = new Screen (SGB_WITHOUT_BORDER, {
            { small_x, small_y }, { small_w, small_h }
        });

        return ({ whole_screen, sgb_with_border, sgb_without_border });
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/game-boy/game-boy.glsl";
    }

    private bool is_gbc_palette () {
        if (palette == "none")
            return false;

        if (palette.has_prefix ("sgb"))
            return false;

        return true;
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        bool has_palettes = model == GAME_BOY || model == GAME_BOY_POCKET;
        bool is_gbc = model == GAME_BOY_COLOR || is_gbc_palette ();
        bool is_gba = model == GAME_BOY_ADVANCE;

        shader.set_uniform_bool ("u_isMonochrome", has_palettes);
        shader.set_uniform_bool ("u_usePalette", has_palettes && palette != "none");
        shader.set_uniform_bool ("u_isGBC", is_gbc);
        shader.set_uniform_bool ("u_isGBA", is_gba);
        shader.set_uniform_int ("u_colorCorrectionMode", color_correction_mode);

        shader.set_uniform_vec3_array ("u_palette", shader_colors);
    }

    public override ScreenType get_screen_type (Hs.Region region) {
        if (model == SUPER_GAME_BOY || model == SUPER_GAME_BOY_2)
            return new CRTScreenType (region, NES);

        if (model == GAME_BOY_ADVANCE)
            return new LCDScreenType (GAME_BOY_ADVANCE);

        if (model == GAME_BOY_COLOR || is_gbc_palette ())
            return new LCDScreenType (GAME_BOY_COLOR);

        if (palette == "none") {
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

        return new CRTScreenType (region, NES);
    }
}
