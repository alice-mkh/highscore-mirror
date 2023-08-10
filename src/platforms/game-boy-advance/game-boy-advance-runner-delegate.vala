// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoyAdvanceRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.GameBoyAdvanceButton> key_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.GameBoyAdvanceButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]        = Hs.GameBoyAdvanceButton.UP;
        key_mapping[Linux.Input.KEY_DOWN]      = Hs.GameBoyAdvanceButton.DOWN;
        key_mapping[Linux.Input.KEY_LEFT]      = Hs.GameBoyAdvanceButton.LEFT;
        key_mapping[Linux.Input.KEY_RIGHT]     = Hs.GameBoyAdvanceButton.RIGHT;
        key_mapping[Linux.Input.KEY_S]         = Hs.GameBoyAdvanceButton.B;
        key_mapping[Linux.Input.KEY_D]         = Hs.GameBoyAdvanceButton.A;
        key_mapping[Linux.Input.KEY_Q]         = Hs.GameBoyAdvanceButton.L;
        key_mapping[Linux.Input.KEY_E]         = Hs.GameBoyAdvanceButton.R;
        key_mapping[Linux.Input.KEY_ENTER]     = Hs.GameBoyAdvanceButton.START;
        key_mapping[Linux.Input.KEY_BACKSPACE] = Hs.GameBoyAdvanceButton.SELECT;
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
}
