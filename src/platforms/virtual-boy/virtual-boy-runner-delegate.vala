// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.VirtualBoyRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.VirtualBoyButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.VirtualBoyButton> button_mapping;
    private VirtualBoyStereoSwitcher? switcher;

    public VirtualBoyStereoSwitcher.StereoMode stereo_mode { get; set; }
    public bool gray_colors { get; set; }

    private bool dpad_pressed[8];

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

        switcher = new VirtualBoyStereoSwitcher ();
        switcher.bind_property ("stereo-mode", this, "stereo-mode", SYNC_CREATE);
        switcher.bind_property ("gray-colors", this, "gray-colors", SYNC_CREATE);

        notify["stereo-mode"].connect (() => {
            runner.redraw ();
        });
        notify["gray-colors"].connect (() => {
            runner.redraw ();
        });
    }

    public override float get_texture_width_multiplier () {
        if (stereo_mode == SIDE_BY_SIDE)
            return 2;

        return 1;
    }

    public override void snapshot_frame (
        Gtk.Snapshot snapshot,
        Gdk.Texture texture,
        Gsk.ScalingFilter filter,
        Graphene.Rect rect
    ) {
        Graphene.Vec4 vec = {};
        vec.init_from_float ({ 0, 0, 0, 1 });

        float r = 1;
        float g = gray_colors ? 1 : 0;
        float b = gray_colors ? 1 : 0;

        if (stereo_mode == SIDE_BY_SIDE) {
            Graphene.Matrix l_matrix = {}, r_matrix = {};
            l_matrix.init_from_float ({
                r, g, b, 0,
                0, 0, 0, 0,
                0, 0, 0, 0,
                0, 0, 0, 1,
            });
            r_matrix.init_from_float ({
                0, 0, 0, 0,
                0, 0, 0, 0,
                r, g, b, 0,
                0, 0, 0, 1,
            });

            Graphene.Rect l_rect = rect, r_rect = rect;

            l_rect.size.width /= 2;
            r_rect.size.width /= 2;
            r_rect.origin.x += l_rect.size.width;

            snapshot.push_color_matrix (l_matrix, vec);
            snapshot.append_scaled_texture (texture, filter, l_rect);
            snapshot.pop ();

            snapshot.push_color_matrix (r_matrix, vec);
            snapshot.append_scaled_texture (texture, filter, r_rect);
            snapshot.pop ();

            return;
        }

        Graphene.Matrix matrix = {};
        if (stereo_mode == LEFT_ONLY) {
            matrix.init_from_float ({
                r, g, b, 0,
                0, 0, 0, 0,
                0, 0, 0, 0,
                0, 0, 0, 1,
            });
        } else if (stereo_mode == RIGHT_ONLY) {
            matrix.init_from_float ({
                0, 0, 0, 0,
                0, 0, 0, 0,
                r, g, b, 0,
                0, 0, 0, 1,
            });
        } else if (stereo_mode == RED_BLUE) {
            matrix.init_from_float ({
                1, 0, 0, 0,
                0, 0, 0, 0,
                0, 0, 1, 0,
                0, 0, 0, 1,
            });
        } else {
            matrix.init_from_float ({
                1, 0, 0, 0,
                0, 0, 0, 0,
                0, 1, 1, 0,
                0, 0, 0, 1,
            });
        }

        snapshot.push_color_matrix (matrix, vec);
        snapshot.append_scaled_texture (texture, filter, rect);
        snapshot.pop ();
    }

    public override bool key_pressed (int keycode) {
        var vb_core = runner.core as Hs.VirtualBoyCore;

        if (keycode in key_mapping) {
            vb_core.button_pressed (key_mapping[keycode]);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var vb_core = runner.core as Hs.VirtualBoyCore;

        if (keycode in key_mapping)
            vb_core.button_released (key_mapping[keycode]);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        var vb_core = runner.core as Hs.VirtualBoyCore;

        if (!(button in button_mapping))
            return;

        var btn = button_mapping[button];

        if (btn == L_UP || btn == L_DOWN || btn == L_LEFT || btn == L_RIGHT) {
            update_left_dpad_state (gamepad);
            return;
        }

        vb_core.button_pressed (btn);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        var vb_core = runner.core as Hs.VirtualBoyCore;

        if (!(button in button_mapping))
            return;

        var btn = button_mapping[button];

        if (btn == L_UP || btn == L_DOWN || btn == L_LEFT || btn == L_RIGHT) {
            update_left_dpad_state (gamepad);
            return;
        }

        vb_core.button_released (btn);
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
        var vb_core = runner.core as Hs.VirtualBoyCore;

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

            if (up_pressed)
                vb_core.button_pressed (Hs.VirtualBoyButton.L_UP);
            else
                vb_core.button_released (Hs.VirtualBoyButton.L_UP);
        }

        if (down_pressed != dpad_pressed[Hs.VirtualBoyButton.L_DOWN]) {
            dpad_pressed[Hs.VirtualBoyButton.L_DOWN] = down_pressed;

            if (down_pressed)
                vb_core.button_pressed (Hs.VirtualBoyButton.L_DOWN);
            else
                vb_core.button_released (Hs.VirtualBoyButton.L_DOWN);
        }

        if (left_pressed != dpad_pressed[Hs.VirtualBoyButton.L_LEFT]) {
            dpad_pressed[Hs.VirtualBoyButton.L_LEFT] = left_pressed;

            if (left_pressed)
                vb_core.button_pressed (Hs.VirtualBoyButton.L_LEFT);
            else
                vb_core.button_released (Hs.VirtualBoyButton.L_LEFT);
        }

        if (right_pressed != dpad_pressed[Hs.VirtualBoyButton.L_RIGHT]) {
            dpad_pressed[Hs.VirtualBoyButton.L_RIGHT] = right_pressed;

            if (right_pressed)
                vb_core.button_pressed (Hs.VirtualBoyButton.L_RIGHT);
            else
                vb_core.button_released (Hs.VirtualBoyButton.L_RIGHT);
        }
    }

    private void update_right_dpad_state (Gamepad gamepad) {
        var vb_core = runner.core as Hs.VirtualBoyCore;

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

            if (up_pressed)
                vb_core.button_pressed (Hs.VirtualBoyButton.R_UP);
            else
                vb_core.button_released (Hs.VirtualBoyButton.R_UP);
        }

        if (down_pressed != dpad_pressed[Hs.VirtualBoyButton.R_DOWN]) {
            dpad_pressed[Hs.VirtualBoyButton.R_DOWN] = down_pressed;

            if (down_pressed)
                vb_core.button_pressed (Hs.VirtualBoyButton.R_DOWN);
            else
                vb_core.button_released (Hs.VirtualBoyButton.R_DOWN);
        }

        if (left_pressed != dpad_pressed[Hs.VirtualBoyButton.R_LEFT]) {
            dpad_pressed[Hs.VirtualBoyButton.R_LEFT] = left_pressed;

            if (left_pressed)
                vb_core.button_pressed (Hs.VirtualBoyButton.R_LEFT);
            else
                vb_core.button_released (Hs.VirtualBoyButton.R_LEFT);
        }

        if (right_pressed != dpad_pressed[Hs.VirtualBoyButton.R_RIGHT]) {
            dpad_pressed[Hs.VirtualBoyButton.R_RIGHT] = right_pressed;

            if (right_pressed)
                vb_core.button_pressed (Hs.VirtualBoyButton.R_RIGHT);
            else
                vb_core.button_released (Hs.VirtualBoyButton.R_RIGHT);
        }
    }

    public override Gtk.Widget? get_header_widget () {
        return switcher;
    }
}
