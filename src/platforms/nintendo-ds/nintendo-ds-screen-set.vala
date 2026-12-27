// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.NintendoDs.ColorCorrectionMode {
    DS_LITE,
    ORIGINAL;

    public string get_display_name () {
        switch (this) {
            case DS_LITE:
                return _("DS Lite");
            case ORIGINAL:
                return _("Original");
            default:
                assert_not_reached ();
        }
    }
    public string to_string () {
        switch (this) {
            case DS_LITE:
                return "ds-lite";
            case ORIGINAL:
                return "original";
            default:
                assert_not_reached ();
        }
    }

    public static ColorCorrectionMode? from_string (string value) {
        if (value == "ds-lite")
            return DS_LITE;

        if (value == "original")
            return ORIGINAL;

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

    public Game game { get; construct; }
    public unowned Runner? runner { get; construct; }
    public Snapshot? snapshot { get; construct; }

    public LayoutMode layout_mode { get; set; }
    public bool screen_gap { get; set; }
    public bool bottom_screen_left { get; set; }
    public bool show_bottom_screen { get; set; }
    public bool flipped { get; set; }
    public bool lid_closed { get; set; }

    private ColorCorrectionMode color_correction_mode;
    private GameSettings game_settings;
    private Settings settings;

    public ScreenSet (Mode mode, Game game, Runner? runner, Snapshot? snapshot) {
        Object (mode: mode, game: game, runner: runner, snapshot: snapshot);
    }

    construct {
        notify["layout-mode"].connect (() => update_layout (true));
        notify["screen-gap"].connect (() => update_layout (true));
        notify["bottom-screen-left"].connect (() => update_layout (true));
        notify["show-bottom-screen"].connect (() => update_layout (true));
        notify["flipped"].connect (() => update_layout (true));
        notify["lid-closed"].connect (update_placeholder);

        if (snapshot != null) {
            var metadata = snapshot.platform_metadata as SnapshotMetadata;

            lid_closed = metadata.lid_closed;

            if (runner != null) {
                var delegate = runner.delegate as RunnerDelegate;

                delegate.bind_property ("lid-closed", this, "lid-closed", DEFAULT);
            }
        } else if (runner != null) {
            var delegate = runner.delegate as RunnerDelegate;

            delegate.bind_property ("lid-closed", this, "lid-closed", SYNC_CREATE);
        }

        update_layout (false);
        update_placeholder ();

        game_settings = game.get_settings ();
        settings = game_settings.get_platform (NINTENDO_DS);

        settings.bind ("layout-mode",        this, "layout-mode",        GET);
        settings.bind ("screen-gap",         this, "screen-gap",         GET);
        settings.bind ("bottom-screen-left", this, "bottom-screen-left", GET);
        settings.bind ("show-bottom-screen", this, "show-bottom-screen", GET);
        settings.bind ("flipped",            this, "flipped",            GET);

        game_settings.changed["nintendo-ds:color-correction-mode"].connect (
            notify_color_correction_mode_cb
        );

        notify_color_correction_mode_cb ();

        placeholder_icon_name = "nintendo-ds-closed-symbolic";
        placeholder_title = _("Lid Closed");
        placeholder_description = _("Open the lid to resume the game");
        placeholder_button_label = _("Open Lid");
    }

    ~ScreenSet () {
        game_settings.changed["nintendo-ds:color-correction-mode"].disconnect (
            notify_color_correction_mode_cb
        );
    }

    private void notify_color_correction_mode_cb () {
        color_correction_mode = (ColorCorrectionMode) game_settings.get_enum (
            "color-correction-mode", NINTENDO_DS
        );
        filter_changed ();
        filter_platform_changed ();
    }


    private void update_layout (bool animate) {
        var metadata = game.metadata as Metadata;
        float gap = metadata.get_screen_gap ();

        switch (layout_mode) {
            case VERTICAL:
                layout = new VerticalLayout (screen_gap ? gap : 0);
                secondary_layout = null;
                break;
            case BOOK:
                if (flipped)
                    layout = new VerticalLayout (screen_gap ? gap : 0, 90_DEG);
                else
                    layout = new VerticalLayout (screen_gap ? gap : 0, 270_DEG);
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
        touch_overlay_changed ();
    }

    private void update_placeholder () {
        has_placeholder = lid_closed;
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

    public override VideoFilterPlatform get_filter_platform () {
        switch (color_correction_mode) {
            case DS_LITE:
                return NINTENDO_DS_LITE;
            case ORIGINAL:
                return NINTENDO_DS;
            default:
                assert_not_reached ();
        }
    }

    public override string? get_effective_touch_overlay_name (string? name) {
        if (name == "nintendo-ds" && layout_mode == VERTICAL)
            return "nintendo-ds-vertical";

        return name;
    }
}
