// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoyAdvanceRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.GameBoyAdvanceButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.GameBoyAdvanceButton> button_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.GameBoyAdvanceButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]        = UP;
        key_mapping[Linux.Input.KEY_DOWN]      = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]      = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT]     = RIGHT;
        key_mapping[Linux.Input.KEY_S]         = B;
        key_mapping[Linux.Input.KEY_D]         = A;
        key_mapping[Linux.Input.KEY_Q]         = L;
        key_mapping[Linux.Input.KEY_E]         = R;
        key_mapping[Linux.Input.KEY_ENTER]     = START;
        key_mapping[Linux.Input.KEY_BACKSPACE] = SELECT;

        button_mapping = new HashTable<Gamepad.Button, Hs.GameBoyAdvanceButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.DPAD_UP]     = UP;
        button_mapping[Gamepad.Button.DPAD_DOWN]   = DOWN;
        button_mapping[Gamepad.Button.DPAD_LEFT]   = LEFT;
        button_mapping[Gamepad.Button.DPAD_RIGHT]  = RIGHT;
        button_mapping[Gamepad.Button.FACE_BOTTOM] = B;
        button_mapping[Gamepad.Button.FACE_RIGHT]  = A;
        button_mapping[Gamepad.Button.L]           = L;
        button_mapping[Gamepad.Button.R]           = R;
        button_mapping[Gamepad.Button.START]       = START;
        button_mapping[Gamepad.Button.SELECT]      = SELECT;
    }

    public override bool key_pressed (int keycode) {
        var gba_core = runner.core as Hs.GameBoyAdvanceCore;

        if (keycode in key_mapping) {
            gba_core.button_pressed (key_mapping[keycode]);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var gba_core = runner.core as Hs.GameBoyAdvanceCore;

        if (keycode in key_mapping)
            gba_core.button_released (key_mapping[keycode]);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        var gba_core = runner.core as Hs.GameBoyAdvanceCore;

        if (button in button_mapping)
            gba_core.button_pressed (button_mapping[button]);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        var gba_core = runner.core as Hs.GameBoyAdvanceCore;

        if (button in button_mapping)
            gba_core.button_released (button_mapping[button]);
    }
}
