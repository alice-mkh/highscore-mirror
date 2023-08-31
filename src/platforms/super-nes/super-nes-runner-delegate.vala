// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.SuperNesRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.SuperNesButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.SuperNesButton> button_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.SuperNesButton> (direct_hash, direct_equal);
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

        button_mapping = new HashTable<Gamepad.Button, Hs.SuperNesButton> (direct_hash, direct_equal);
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
    }

    public override bool key_pressed (int keycode) {
        var snes_core = runner.core as Hs.SuperNesCore;

        if (keycode in key_mapping) {
            snes_core.button_pressed (0, key_mapping[keycode]);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var snes_core = runner.core as Hs.SuperNesCore;

        if (keycode in key_mapping)
            snes_core.button_released (0, key_mapping[keycode]);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        var snes_core = runner.core as Hs.SuperNesCore;

        if (button in button_mapping)
            snes_core.button_pressed (0, button_mapping[button]);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        var snes_core = runner.core as Hs.SuperNesCore;

        if (button in button_mapping)
            snes_core.button_released (0, button_mapping[button]);
    }
}
