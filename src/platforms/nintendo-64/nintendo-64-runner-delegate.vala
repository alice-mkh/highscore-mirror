// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Nintendo64RunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.Nintendo64Button> key_mapping;

    private bool up_pressed;
    private bool down_pressed;
    private bool left_pressed;
    private bool right_pressed;

    construct {
        key_mapping = new HashTable<int, Hs.Nintendo64Button> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_I] = Hs.Nintendo64Button.UP;
        key_mapping[Linux.Input.KEY_K] = Hs.Nintendo64Button.DOWN;
        key_mapping[Linux.Input.KEY_J] = Hs.Nintendo64Button.LEFT;
        key_mapping[Linux.Input.KEY_L] = Hs.Nintendo64Button.RIGHT;
        key_mapping[Linux.Input.KEY_W] = Hs.Nintendo64Button.C_UP;
        key_mapping[Linux.Input.KEY_S] = Hs.Nintendo64Button.C_DOWN;
        key_mapping[Linux.Input.KEY_A] = Hs.Nintendo64Button.C_LEFT;
        key_mapping[Linux.Input.KEY_D] = Hs.Nintendo64Button.C_RIGHT;
        key_mapping[Linux.Input.KEY_X] = Hs.Nintendo64Button.A;
        key_mapping[Linux.Input.KEY_Z] = Hs.Nintendo64Button.B;
        key_mapping[Linux.Input.KEY_LEFTCTRL] = Hs.Nintendo64Button.L;
        key_mapping[Linux.Input.KEY_RIGHTSHIFT] = Hs.Nintendo64Button.R;
        key_mapping[Linux.Input.KEY_LEFTSHIFT] = Hs.Nintendo64Button.Z;
        key_mapping[Linux.Input.KEY_ENTER] = Hs.Nintendo64Button.START;
    }

    public override bool key_pressed (int keycode) {
        var n64_core = runner.core as Hs.Nintendo64Core;

        if (keycode in key_mapping) {
            n64_core.button_pressed (0, key_mapping[keycode]);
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

            update_control_stick ();
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var n64_core = runner.core as Hs.Nintendo64Core;

        if (keycode in key_mapping)
            n64_core.button_released (0, key_mapping[keycode]);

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

            update_control_stick ();
        }
    }

    private void update_control_stick () {
        var n64_core = runner.core as Hs.Nintendo64Core;
        double x = 0, y = 0;

        if (left_pressed != right_pressed) {
            if (left_pressed)
                x = -1;
            else
                x = 1;
        }

        if (up_pressed != down_pressed) {
            if (down_pressed)
                y = -1;
            else
                y = 1;
        }

        if (x.abs () > 0.5 && y.abs () > 0.5) {
            x *= Math.sin (Math.PI / 4);
            y *= Math.sin (Math.PI / 4);
        }

        n64_core.control_stick_moved (0, x, y);
    }
}
