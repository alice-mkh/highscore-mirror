// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.VirtualBoy.RunnerDelegate : Highscore.RunnerDelegate {
    private HashTable<int, Hs.VirtualBoyButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.VirtualBoyButton> button_mapping;

    public StereoMode stereo_mode { get; set; }
    public bool gray_colors { get; set; }

    private bool dpad_pressed[8];

    private Settings settings;

    construct {
        key_mapping = new HashTable<int, Hs.VirtualBoyButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]        = L_UP;
        key_mapping[Linux.Input.KEY_DOWN]      = L_DOWN;
        key_mapping[Linux.Input.KEY_LEFT]      = L_LEFT;
        key_mapping[Linux.Input.KEY_RIGHT]     = L_RIGHT;
        key_mapping[Linux.Input.KEY_W]         = R_UP;
        key_mapping[Linux.Input.KEY_S]         = R_DOWN;
        key_mapping[Linux.Input.KEY_A]         = R_LEFT;
        key_mapping[Linux.Input.KEY_D]         = R_RIGHT;
        key_mapping[Linux.Input.KEY_Z]         = B;
        key_mapping[Linux.Input.KEY_X]         = A;
        key_mapping[Linux.Input.KEY_Q]         = L;
        key_mapping[Linux.Input.KEY_E]         = R;
        key_mapping[Linux.Input.KEY_ENTER]     = START;
        key_mapping[Linux.Input.KEY_BACKSPACE] = SELECT;

        button_mapping = new HashTable<Gamepad.Button, Hs.VirtualBoyButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]     = L_UP;
        button_mapping[Gamepad.Button.DOWN]   = L_DOWN;
        button_mapping[Gamepad.Button.LEFT]   = L_LEFT;
        button_mapping[Gamepad.Button.RIGHT]  = L_RIGHT;
        button_mapping[Gamepad.Button.SOUTH]  = B;
        button_mapping[Gamepad.Button.EAST]   = A;
        button_mapping[Gamepad.Button.L]      = L;
        button_mapping[Gamepad.Button.R]      = R;
        button_mapping[Gamepad.Button.START]  = START;
        button_mapping[Gamepad.Button.SELECT] = SELECT;

        notify["stereo-mode"].connect (() => {
            update_layout ();
            runner.redraw ();
        });
        notify["gray-colors"].connect (() => {
            runner.redraw ();
        });

        var left_screen  = new Screen (0, {{ 0, 0 }, { 1, 1 }});
        left_screen.set_snapshot_func ((snapshot, texture, filter, rect) => {
            snapshot_screen (snapshot, texture, filter, rect, false);
        });

        var right_screen = new Screen (1, {{ 0, 0 }, { 1, 1 }});
        right_screen.set_snapshot_func ((snapshot, texture, filter, rect) => {
            snapshot_screen (snapshot, texture, filter, rect, true);
        });

        runner.set_screens ({ left_screen, right_screen });

        update_layout ();

        settings = new Settings ("org.gnome.World.Highscore2.platforms.virtual-boy");

        settings.bind_with_mapping (
            "stereo-mode", this, "stereo-mode", DEFAULT,
            (value, variant, user_data) => {
                var str = variant.get_string ();
                var mode = StereoMode.from_string (str);

                if (mode == null) {
                    critical ("Unknown stereo mode: %s", str);
                    value = StereoMode.LEFT_ONLY;
                } else {
                    value = (StereoMode) mode;
                }

                return true;
            },
            (value, variant_type, user_data) => {
                var mode = (StereoMode) value.get_enum ();
                return mode.to_string ();
            },
            null, null
        );

        settings.bind ("gray-colors", this, "gray-colors", DEFAULT);
    }

    private void update_layout () {
        ScreenLayout layout;

        if (stereo_mode == SIDE_BY_SIDE)
            layout = new HorizontalLayout ();
        else
            layout = new SingleLayout (0);

        runner.set_screen_layout (layout, false);
    }

    private void snapshot_screen (
        Gtk.Snapshot snapshot,
        Gdk.Texture texture,
        Gsk.ScalingFilter filter,
        Graphene.Rect rect,
        bool right_screen
    ) {
        Graphene.Vec4 vec = {};

        float r = 1;
        float g = gray_colors ? 1 : 0;
        float b = gray_colors ? 1 : 0;

        vec.init_from_float ({ 0, 0, 0, 1 });

        float r1 = 0, g1 = 0, b1 = 0, r2 = 0, g2 = 0, b2 = 0;
        Graphene.Matrix matrix = {};
        if (stereo_mode == LEFT_ONLY) {
            r1 = r;
            g1 = g;
            b1 = b;
        } else if (stereo_mode == RIGHT_ONLY) {
            r2 = r;
            g2 = g;
            b2 = b;
        } else if (stereo_mode == RED_BLUE) {
            r1 = 1;
            b2 = 1;
        } else if (stereo_mode == RED_CYAN) {
            r1 = 1;
            g2 = 1;
            b2 = 1;
       } else {
            if (right_screen) {
                r2 = r;
                g2 = g;
                b2 = b;
            } else {
                r1 = r;
                g1 = g;
                b1 = b;
            }
        }

        matrix.init_from_float ({
            r1, g1, b1, 0,
            0,  0,  0,  0,
            r2, g2, b2, 0,
            0,  0,  0,  1,
        });

        snapshot.push_color_matrix (matrix, vec);
        snapshot.append_scaled_texture (texture, filter, rect);
        snapshot.pop ();
    }

    private void set_button_state (Hs.VirtualBoyButton button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->virtual_boy.buttons, button, pressed);
        });
    }

    public override bool key_pressed (int keycode) {
        if (keycode in key_mapping) {
            set_button_state (key_mapping[keycode], true);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        if (keycode in key_mapping)
            set_button_state (key_mapping[keycode], false);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        if (!(button in button_mapping))
            return;

        var btn = button_mapping[button];

        if (btn == L_UP || btn == L_DOWN || btn == L_LEFT || btn == L_RIGHT) {
            update_left_dpad_state (gamepad);
            return;
        }

        set_button_state (btn, true);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        if (!(button in button_mapping))
            return;

        var btn = button_mapping[button];

        if (btn == L_UP || btn == L_DOWN || btn == L_LEFT || btn == L_RIGHT) {
            update_left_dpad_state (gamepad);
            return;
        }

        set_button_state (btn, false);
    }

    public override void gamepad_analog_moved (Gamepad gamepad, Gamepad.Analog analog, double x, double y) {
        if (analog == LEFT) {
            update_left_dpad_state (gamepad);
            return;
        }

        if (analog == RIGHT) {
            update_right_dpad_state (gamepad);
            return;
        }
    }

    private void update_left_dpad_state (Gamepad gamepad) {
        double x = gamepad.get_analog_x (LEFT);
        double y = gamepad.get_analog_y (LEFT);

        bool up_pressed = gamepad.get_button_pressed (UP);
        bool down_pressed = gamepad.get_button_pressed (DOWN);
        bool left_pressed = gamepad.get_button_pressed (LEFT);
        bool right_pressed = gamepad.get_button_pressed (RIGHT);

        if (Math.sqrt (x * x + y * y) > 0.5) {
            double angle = Math.atan2 (y, x);
            up_pressed    |= (angle >= -Math.PI * 5 / 6) && (angle < -Math.PI     / 6);
            down_pressed  |= (angle >=  Math.PI     / 6) && (angle <  Math.PI * 5 / 6);
            left_pressed  |= (angle >=  Math.PI * 2 / 3) || (angle < -Math.PI * 2 / 3);
            right_pressed |= (angle >= -Math.PI     / 3) && (angle <  Math.PI     / 3);
        }

        if (up_pressed != dpad_pressed[Hs.VirtualBoyButton.L_UP]) {
            dpad_pressed[Hs.VirtualBoyButton.L_UP] = up_pressed;

            set_button_state (Hs.VirtualBoyButton.L_UP, up_pressed);
        }

        if (down_pressed != dpad_pressed[Hs.VirtualBoyButton.L_DOWN]) {
            dpad_pressed[Hs.VirtualBoyButton.L_DOWN] = down_pressed;

            set_button_state (Hs.VirtualBoyButton.L_DOWN, down_pressed);
        }

        if (left_pressed != dpad_pressed[Hs.VirtualBoyButton.L_LEFT]) {
            dpad_pressed[Hs.VirtualBoyButton.L_LEFT] = left_pressed;

            set_button_state (Hs.VirtualBoyButton.L_LEFT, left_pressed);
        }

        if (right_pressed != dpad_pressed[Hs.VirtualBoyButton.L_RIGHT]) {
            dpad_pressed[Hs.VirtualBoyButton.L_RIGHT] = right_pressed;

            set_button_state (Hs.VirtualBoyButton.L_RIGHT, right_pressed);
        }
    }

    private void update_right_dpad_state (Gamepad gamepad) {
        double x = gamepad.get_analog_x (RIGHT);
        double y = gamepad.get_analog_y (RIGHT);

        bool up_pressed = false;
        bool down_pressed = false;
        bool left_pressed = false;
        bool right_pressed = false;

        if (Math.sqrt (x * x + y * y) > 0.5) {
            double angle = Math.atan2 (y, x);
            up_pressed    |= (angle >= -Math.PI * 5 / 6) && (angle < -Math.PI     / 6);
            down_pressed  |= (angle >=  Math.PI     / 6) && (angle <  Math.PI * 5 / 6);
            left_pressed  |= (angle >=  Math.PI * 2 / 3) || (angle < -Math.PI * 2 / 3);
            right_pressed |= (angle >= -Math.PI     / 3) && (angle <  Math.PI     / 3);
        }

        if (up_pressed != dpad_pressed[Hs.VirtualBoyButton.R_UP]) {
            dpad_pressed[Hs.VirtualBoyButton.R_UP] = up_pressed;

            set_button_state (Hs.VirtualBoyButton.R_UP, up_pressed);
        }

        if (down_pressed != dpad_pressed[Hs.VirtualBoyButton.R_DOWN]) {
            dpad_pressed[Hs.VirtualBoyButton.R_DOWN] = down_pressed;

            set_button_state (Hs.VirtualBoyButton.R_DOWN, down_pressed);
        }

        if (left_pressed != dpad_pressed[Hs.VirtualBoyButton.R_LEFT]) {
            dpad_pressed[Hs.VirtualBoyButton.R_LEFT] = left_pressed;

            set_button_state (Hs.VirtualBoyButton.R_LEFT, left_pressed);
        }

        if (right_pressed != dpad_pressed[Hs.VirtualBoyButton.R_RIGHT]) {
            dpad_pressed[Hs.VirtualBoyButton.R_RIGHT] = right_pressed;

            set_button_state (Hs.VirtualBoyButton.R_RIGHT, right_pressed);
        }
    }

    public override Gtk.Widget? create_header_widget () {
        var switcher = new StereoSwitcher ();

        bind_property ("stereo-mode", switcher, "stereo-mode", SYNC_CREATE | BIDIRECTIONAL);
        bind_property ("gray-colors", switcher, "gray-colors", SYNC_CREATE | BIDIRECTIONAL);

        return switcher;
    }
}
