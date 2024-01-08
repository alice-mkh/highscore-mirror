// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NintendoDs.RunnerDelegate : Highscore.RunnerDelegate {
    private const int MAIN_ID = 0;
    private const int TOUCH_ID = 1;

    private HashTable<int, Hs.NintendoDsButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.NintendoDsButton> button_mapping;

    public LayoutMode layout_mode { get; set; }
    public bool show_bottom_screen { get; set; }
    public bool allow_rotation { get; set; }
    public bool rotate_clockwise { get; set; }

    public LayoutMode last_layout_mode = VERTICAL;

    private Settings settings;

    construct {
        key_mapping = new HashTable<int, Hs.NintendoDsButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]        = UP;
        key_mapping[Linux.Input.KEY_DOWN]      = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]      = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT]     = RIGHT;
        key_mapping[Linux.Input.KEY_W]         = X;
        key_mapping[Linux.Input.KEY_A]         = Y;
        key_mapping[Linux.Input.KEY_S]         = B;
        key_mapping[Linux.Input.KEY_D]         = A;
        key_mapping[Linux.Input.KEY_Q]         = L;
        key_mapping[Linux.Input.KEY_E]         = R;
        key_mapping[Linux.Input.KEY_ENTER]     = START;
        key_mapping[Linux.Input.KEY_BACKSPACE] = SELECT;

        button_mapping = new HashTable<Gamepad.Button, Hs.NintendoDsButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]     = UP;
        button_mapping[Gamepad.Button.DOWN]   = DOWN;
        button_mapping[Gamepad.Button.LEFT]   = LEFT;
        button_mapping[Gamepad.Button.RIGHT]  = RIGHT;
        button_mapping[Gamepad.Button.SOUTH]  = B;
        button_mapping[Gamepad.Button.EAST]   = A;
        button_mapping[Gamepad.Button.WEST]   = Y;
        button_mapping[Gamepad.Button.NORTH]  = X;
        button_mapping[Gamepad.Button.L]      = L;
        button_mapping[Gamepad.Button.R]      = R;
        button_mapping[Gamepad.Button.START]  = START;
        button_mapping[Gamepad.Button.SELECT] = SELECT;

        runner.uses_pointer = true;

        var top_screen    = new Screen (MAIN_ID,  {{ 0, 0    }, { 1, 0.5f }});
        var bottom_screen = new Screen (TOUCH_ID, {{ 0, 0.5f }, { 1, 0.5f }});
        bottom_screen.cursor = CROSSHAIR;

        runner.set_screens ({ top_screen, bottom_screen });

        notify["layout-mode"].connect (() => {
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

        settings = new Settings ("org.gnome.World.Highscore2.platforms.nintendo-ds");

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
            case SIDE_BY_SIDE_LEFT:
                layout = new HorizontalLayout (true);
                break;
            case SIDE_BY_SIDE_RIGHT:
                layout = new HorizontalLayout (false);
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

    private void set_button_state (Hs.NintendoDsButton button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->nintendo_ds.buttons, button, pressed);
        });
    }

    private void set_touch_state (bool pressed, double x, double y) {
        runner.input_buffer.modify_input_state (state => {
            state->nintendo_ds.touch_pressed = pressed;
            state->nintendo_ds.touch_x = x;
            state->nintendo_ds.touch_y = y;
        });
    }

    public override bool key_pressed (int keycode) {
        if (keycode in key_mapping) {
            set_button_state (key_mapping[keycode], true);
            return true;
        }

        if (keycode == Linux.Input.KEY_SPACE &&
            (layout_mode == SINGLE_SCREEN || layout_mode == VERTICAL)) {
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        if (keycode in key_mapping)
            set_button_state (key_mapping[keycode], false);

        if (keycode == Linux.Input.KEY_SPACE) {
            if (layout_mode == SINGLE_SCREEN)
                show_bottom_screen = !show_bottom_screen;
            else if (layout_mode == VERTICAL)
                rotate_clockwise = !rotate_clockwise;
        }
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (button_mapping[button], true);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (button_mapping[button], false);

        if (button == R3) {
            if (layout_mode == SINGLE_SCREEN)
                show_bottom_screen = !show_bottom_screen;
            else if (layout_mode == VERTICAL)
                rotate_clockwise = !rotate_clockwise;
        }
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
}
