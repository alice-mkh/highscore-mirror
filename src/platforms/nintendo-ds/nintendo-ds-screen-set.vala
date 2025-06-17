// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.NintendoDs.ColorCorrectionMode {
    ORIGINAL,
    DS_LITE;

    public string get_display_name () {
        switch (this) {
            case ORIGINAL:
                return _("Original");
            case DS_LITE:
                return _("DS Lite");
            default:
                assert_not_reached ();
        }
    }
    public string to_string () {
        switch (this) {
            case ORIGINAL:
                return "original";
            case DS_LITE:
                return "ds-lite";
            default:
                assert_not_reached ();
        }
    }

    public static ColorCorrectionMode? from_string (string value) {
        if (value == "original")
            return ORIGINAL;

        if (value == "ds-lite")
            return DS_LITE;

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

public class Highscore.NintendoDs.ScreenSet : Highscore.ScreenSet {
    public const int MAIN_ID = 0;
    public const int TOUCH_ID = 1;

    public LayoutMode layout_mode { get; set; }
    public bool bottom_screen_left { get; set; }
    public bool show_bottom_screen { get; set; }
    public bool flipped { get; set; }

    private ColorCorrectionMode color_correction_mode;
    private GameSettings game_settings;
    private Settings settings;

    construct {
        notify["layout-mode"].connect (() => update_layout (true));
        notify["bottom-screen-left"].connect (() => update_layout (true));
        notify["show-bottom-screen"].connect (() => update_layout (true));
        notify["flipped"].connect (() => update_layout (true));

        update_layout (false);

        game_settings = new GameSettings (game);
        settings = game_settings.get_platform ();

        LayoutMode.bind_settings (
            settings, "layout-mode", this, "layout-mode", GET
        );

        settings.bind ("bottom-screen-left", this, "bottom-screen-left", GET);
        settings.bind ("show-bottom-screen", this, "show-bottom-screen", GET);
        settings.bind ("flipped",            this, "flipped",            GET);

        game_settings.changed.connect (key => {
            if (key != "color-correction-mode")
                return;

            color_correction_mode = (ColorCorrectionMode) game_settings.get_enum ("color-correction-mode");
            filter_changed ();
            screen_type_changed ();
        });

        color_correction_mode = (ColorCorrectionMode) game_settings.get_enum ("color-correction-mode");
    }

    private void update_layout (bool animate) {
        var metadata = game.metadata as Metadata;
        float gap = metadata.get_screen_gap ();

        switch (layout_mode) {
            case VERTICAL:
                layout = new VerticalLayout (gap);
                secondary_layout = null;
                break;
            case BOOK:
                if (flipped)
                    layout = new VerticalLayout (gap, 90_DEG);
                else
                    layout = new VerticalLayout (gap, 270_DEG);
                secondary_layout = null;
                break;
            case SIDE_BY_SIDE:
                layout = new HorizontalLayout (bottom_screen_left);
                secondary_layout = null;
                break;
            case SINGLE_SCREEN:
                layout = new FocusLayout (
                    show_bottom_screen ? TOUCH_ID : MAIN_ID, gap
                );
                secondary_layout = null;
                break;
            case SEPARATE_WINDOWS:
                layout = new SingleLayout (
                    show_bottom_screen ? TOUCH_ID : MAIN_ID
                );
                secondary_layout = new SingleLayout (
                    show_bottom_screen ? MAIN_ID : TOUCH_ID
                );
                break;
            default:
                assert_not_reached ();
        }

        layout_changed (animate);
        secondary_layout_changed (animate);
    }

    public override Screen[] get_screens () {
        var top_screen    = new Screen (MAIN_ID,  {{ 0, 0    }, { 1, 0.5f }});
        var bottom_screen = new Screen (TOUCH_ID, {{ 0, 0.5f }, { 1, 0.5f }});

        return ({ top_screen, bottom_screen });
    }

    public override string get_filter_path () {
        return "/app/drey/Highscore/platforms/nintendo-ds/nintendo-ds.glsl";
    }

    public override void setup_filter (GLShader shader, int screen_id) {
        shader.set_uniform_int ("u_colorCorrectionMode", color_correction_mode);
    }

    public override ScreenType get_screen_type (Hs.Region region) {
        switch (color_correction_mode) {
            case ORIGINAL:
                return new LCDScreenType (NINTENDO_DS);
            case DS_LITE:
                return new LCDScreenType (NINTENDO_DS_LITE);
            default:
                assert_not_reached ();
        }
    }
}
