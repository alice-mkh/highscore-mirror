// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Nintendo64RunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.Nintendo64Button> key_mapping;
    private HashTable<Gamepad.Button, Hs.Nintendo64Button> button_mapping;
    private HashTable<Gamepad.Button, Hs.Nintendo64Button> c_button_mapping;

    private bool[] buttons_pressed;

    private bool up_pressed;
    private bool down_pressed;
    private bool left_pressed;
    private bool right_pressed;

    construct {
        key_mapping = new HashTable<int, Hs.Nintendo64Button> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_I]          = UP;
        key_mapping[Linux.Input.KEY_K]          = DOWN;
        key_mapping[Linux.Input.KEY_J]          = LEFT;
        key_mapping[Linux.Input.KEY_L]          = RIGHT;
        key_mapping[Linux.Input.KEY_W]          = C_UP;
        key_mapping[Linux.Input.KEY_S]          = C_DOWN;
        key_mapping[Linux.Input.KEY_A]          = C_LEFT;
        key_mapping[Linux.Input.KEY_D]          = C_RIGHT;
        key_mapping[Linux.Input.KEY_X]          = A;
        key_mapping[Linux.Input.KEY_Z]          = B;
        key_mapping[Linux.Input.KEY_LEFTCTRL]   = L;
        key_mapping[Linux.Input.KEY_RIGHTSHIFT] = R;
        key_mapping[Linux.Input.KEY_LEFTSHIFT]  = Z;
        key_mapping[Linux.Input.KEY_ENTER]      = START;

        button_mapping = new HashTable<Gamepad.Button, Hs.Nintendo64Button> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]    = UP;
        button_mapping[Gamepad.Button.DOWN]  = DOWN;
        button_mapping[Gamepad.Button.LEFT]  = LEFT;
        button_mapping[Gamepad.Button.RIGHT] = RIGHT;
        button_mapping[Gamepad.Button.SOUTH] = A;
        button_mapping[Gamepad.Button.WEST]  = B;
        button_mapping[Gamepad.Button.L]     = L;
        button_mapping[Gamepad.Button.R]     = R;
        button_mapping[Gamepad.Button.L2]    = Z;
        button_mapping[Gamepad.Button.START] = START;

        c_button_mapping = new HashTable<Gamepad.Button, Hs.Nintendo64Button> (direct_hash, direct_equal);
        c_button_mapping[Gamepad.Button.NORTH] = C_UP;
        c_button_mapping[Gamepad.Button.SOUTH] = C_DOWN;
        c_button_mapping[Gamepad.Button.WEST]  = C_LEFT;
        c_button_mapping[Gamepad.Button.EAST]  = C_RIGHT;

        buttons_pressed = new bool[Hs.NINTENDO_64_N_BUTTONS * Hs.NINTENDO_64_MAX_PLAYERS];
    }

    public override async void after_load () throws Error {
        var n64_proxy = runner.platform_proxy as Nintendo64Proxy;

        yield n64_proxy.set_controller_present (0, true);
    }

    private void set_gamepad_button_state (int player, Hs.Nintendo64Button button, bool pressed) {
        int index = button + Hs.NINTENDO_64_N_BUTTONS * player;

        if (buttons_pressed[index] == pressed)
            return;

        buttons_pressed[index] = pressed;

        Nintendo64InputData* input_data = runner.input_buffer.get_input_data ();

        runner.input_buffer.lock ();
        input_data->buttons[
            input_data->get_button_index (player, button)
        ] = pressed;
        runner.input_buffer.invalidate ();
        runner.input_buffer.unlock ();
    }

    private void move_control_stick (int player, double x, double y) {
        Nintendo64InputData* input_data = runner.input_buffer.get_input_data ();

        runner.input_buffer.lock ();
        input_data->control_stick_x[player] = x;
        input_data->control_stick_y[player] = y;
        runner.input_buffer.invalidate ();
        runner.input_buffer.unlock ();
    }

    public override bool key_pressed (int keycode) {
        if (keycode in key_mapping) {
            set_gamepad_button_state (0, key_mapping[keycode], true);
            return true;
        }

        if (keycode == Linux.Input.KEY_UP ||
            keycode == Linux.Input.KEY_DOWN ||
            keycode == Linux.Input.KEY_LEFT ||
            keycode == Linux.Input.KEY_RIGHT) {
            if (keycode == Linux.Input.KEY_UP)
                up_pressed = true;
            else if (keycode == Linux.Input.KEY_DOWN)
                down_pressed = true;
            else if (keycode == Linux.Input.KEY_LEFT)
                left_pressed = true;
            else if (keycode == Linux.Input.KEY_RIGHT)
                right_pressed = true;

            update_control_stick_keys ();
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        if (keycode in key_mapping)
            set_gamepad_button_state (0, key_mapping[keycode], false);

        if (keycode == Linux.Input.KEY_UP ||
            keycode == Linux.Input.KEY_DOWN ||
            keycode == Linux.Input.KEY_LEFT ||
            keycode == Linux.Input.KEY_RIGHT) {
            if (keycode == Linux.Input.KEY_UP)
                up_pressed = false;
            else if (keycode == Linux.Input.KEY_DOWN)
                down_pressed = false;
            else if (keycode == Linux.Input.KEY_LEFT)
                left_pressed = false;
            else if (keycode == Linux.Input.KEY_RIGHT)
                right_pressed = false;

            update_control_stick_keys ();
        }
    }

    private void update_control_stick_keys () {
        double x = 0, y = 0;

        if (left_pressed != right_pressed) {
            if (left_pressed)
                x = -1;
            else
                x = 1;
        }

        if (up_pressed != down_pressed) {
            if (up_pressed)
                y = -1;
            else
                y = 1;
        }

        if (x.abs () > 0.5 && y.abs () > 0.5) {
            x *= Math.sin (Math.PI / 4);
            y *= Math.sin (Math.PI / 4);
        }

        move_control_stick (0, x, y);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        if (button == R2) {
            foreach (var btn in c_button_mapping.get_keys ()) {
                if (!gamepad.get_button_pressed (btn))
                    continue;

                set_gamepad_button_state (0, c_button_mapping[btn], true);

                if (btn in button_mapping)
                    set_gamepad_button_state (0, button_mapping[btn], false);
            }

            return;
        }

        if (button in c_button_mapping && gamepad.get_button_pressed (R2)) {
            set_gamepad_button_state (0, c_button_mapping[button], true);
            return;
        }

        if (button in button_mapping)
            set_gamepad_button_state (0, button_mapping[button], true);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        if (button == R2) {
            foreach (var btn in c_button_mapping.get_keys ()) {
                if (!gamepad.get_button_pressed (btn))
                    continue;

                set_gamepad_button_state (0, c_button_mapping[btn], false);

                if (btn in button_mapping)
                    set_gamepad_button_state (0, button_mapping[btn], true);
            }

            return;
        }

        if (button in c_button_mapping)
            set_gamepad_button_state (0, c_button_mapping[button], false);

        if (button in button_mapping)
            set_gamepad_button_state (0, button_mapping[button], false);
    }

    public override void gamepad_analog_moved (Gamepad gamepad, Gamepad.Analog analog, double x, double y) {
        if (analog == LEFT)
            move_control_stick (0, x, y);
    }
}
