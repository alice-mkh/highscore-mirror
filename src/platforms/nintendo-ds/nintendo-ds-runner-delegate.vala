// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NintendoDs.RunnerDelegate : Highscore.RunnerDelegate {
    public const int MAIN_ID = 0;
    public const int TOUCH_ID = 1;

    public LayoutMode layout_mode { get; set; }
    public bool bottom_screen_left { get; set; }
    public bool show_bottom_screen { get; set; }
    public bool allow_rotation { get; set; }
    public bool rotate_clockwise { get; set; }

    public LayoutMode last_layout_mode = VERTICAL;

    private Settings settings;

    construct {
        runner.uses_pointer = true;

        var top_screen    = new Screen (MAIN_ID,  {{ 0, 0    }, { 1, 0.5f }});
        var bottom_screen = new Screen (TOUCH_ID, {{ 0, 0.5f }, { 1, 0.5f }});

        runner.set_screens ({ top_screen, bottom_screen });
        runner.set_cursor (TOUCH_ID, CROSSHAIR);

        notify["layout-mode"].connect (() => {
            update_layout (true);
        });
        notify["bottom-screen-left"].connect (() => {
            update_layout (true);
        });
        notify["show-bottom-screen"].connect (() => {
            update_layout (true);
        });
        notify["allow-rotation"].connect (() => {
            update_layout (true);
        });
        notify["rotate-clockwise"].connect (() => {
            update_layout (true);
        });

        update_layout (false);

        var game_settings = new GameSettings (runner.game);

        settings = game_settings.get_platform ();

        settings.bind_with_mapping (
            "layout-mode", this, "layout-mode", DEFAULT,
            (value, variant, user_data) => {
                var str = variant.get_string ();
                var mode = LayoutMode.from_string (str);

                if (mode == null) {
                    critical ("Unknown layout mode: %s", str);
                    value = LayoutMode.VERTICAL;
                } else {
                    value = (LayoutMode) mode;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                var mode = (LayoutMode) value.get_enum ();
                return mode.to_string ();
            },
            null, null
        );

        settings.bind ("bottom-screen-left", this, "bottom-screen-left", DEFAULT);
        settings.bind ("show-bottom-screen", this, "show-bottom-screen", DEFAULT);
        settings.bind ("allow-rotation",     this, "allow-rotation",     DEFAULT);
        settings.bind ("rotate-clockwise",   this, "rotate-clockwise",   DEFAULT);
    }

    private void update_layout (bool animate) {
        var metadata = runner.game.metadata as Metadata;
        float gap = metadata.get_screen_gap ();

        ScreenLayout layout;
        ScreenLayout? secondary_layout = null;
        string name = "";
        string secondary_name = "";
        switch (layout_mode) {
            case VERTICAL:
                if (allow_rotation && rotate_clockwise)
                    layout = new VerticalLayout (gap, 90_DEG);
                else if (allow_rotation)
                    layout = new VerticalLayout (gap, 270_DEG);
                else
                    layout = new VerticalLayout (gap);
                break;
            case SIDE_BY_SIDE:
                layout = new HorizontalLayout (bottom_screen_left);
                break;
            case SINGLE_SCREEN:
                layout = new FocusLayout (
                    show_bottom_screen ? TOUCH_ID : MAIN_ID, gap
                );
                break;
            case SEPARATE_WINDOWS:
                layout = new SingleLayout (
                    show_bottom_screen ? TOUCH_ID : MAIN_ID
                );
                secondary_layout = new SingleLayout (
                    show_bottom_screen ? MAIN_ID : TOUCH_ID
                );
                name = show_bottom_screen ? _("Bottom Screen") : _("Top Screen");
                secondary_name = show_bottom_screen ? _("Top Screen") : _("Bottom Screen");
                break;
            default:
                assert_not_reached ();
        }

        runner.view_name = name;
        runner.set_screen_layout (layout, animate);

        runner.secondary_view_name = secondary_name;
        runner.set_secondary_screen_layout (secondary_layout, animate);

        if (layout_mode != SEPARATE_WINDOWS)
            last_layout_mode = layout_mode;
    }

    public override void secondary_view_closed () {
        if (layout_mode == SEPARATE_WINDOWS)
            layout_mode = last_layout_mode;
    }

    private void set_touch_state (bool pressed, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->nintendo_ds.touch_pressed = pressed;
            state->nintendo_ds.touch_x = x;
            state->nintendo_ds.touch_y = y;
        });
    }

    public override bool drag_begin (int screen_id, double x, double y) {
        if (screen_id != TOUCH_ID)
            return false;

        set_touch_state (true, x, y);
        return true;
    }

    public override void drag_update (double x, double y) {
        set_touch_state (true, x, y);
    }

    public override void drag_end (double x, double y) {
        set_touch_state (false, 0, 0);
    }

    public override Gtk.Widget? create_header_widget () {
        var switcher = new LayoutSwitcher ();

        bind_property (
            "layout-mode", switcher, "layout-mode", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "bottom-screen-left", switcher, "bottom-screen-left", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "show-bottom-screen", switcher, "show-bottom-screen", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "allow-rotation", switcher, "allow-rotation", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "rotate-clockwise", switcher, "rotate-clockwise", SYNC_CREATE | BIDIRECTIONAL
        );

        return switcher;
    }

    public void swap_screens () {
        if (layout_mode == VERTICAL && allow_rotation)
            rotate_clockwise = !rotate_clockwise;

        if (layout_mode == SIDE_BY_SIDE)
            bottom_screen_left = !bottom_screen_left;

        if (layout_mode == SINGLE_SCREEN)
            show_bottom_screen = !show_bottom_screen;
    }
}
