// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameGearRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.GameGearButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.GameGearButton> button_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.GameGearButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]    = UP;
        key_mapping[Linux.Input.KEY_DOWN]  = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]  = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT] = RIGHT;
        key_mapping[Linux.Input.KEY_S]     = ONE;
        key_mapping[Linux.Input.KEY_D]     = TWO;
        key_mapping[Linux.Input.KEY_ENTER] = START;

        button_mapping = new HashTable<Gamepad.Button, Hs.GameGearButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.DPAD_UP]     = UP;
        button_mapping[Gamepad.Button.DPAD_DOWN]   = DOWN;
        button_mapping[Gamepad.Button.DPAD_LEFT]   = LEFT;
        button_mapping[Gamepad.Button.DPAD_RIGHT]  = RIGHT;
        button_mapping[Gamepad.Button.FACE_BOTTOM] = ONE;
        button_mapping[Gamepad.Button.FACE_RIGHT]  = TWO;
        button_mapping[Gamepad.Button.START]       = START;
    }

    public override bool key_pressed (int keycode) {
        var gg_core = runner.core as Hs.GameGearCore;

        if (keycode in key_mapping) {
            gg_core.button_pressed (key_mapping[keycode]);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var gg_core = runner.core as Hs.GameGearCore;

        if (keycode in key_mapping)
            gg_core.button_released (key_mapping[keycode]);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        var gg_core = runner.core as Hs.GameGearCore;

        if (button in button_mapping)
            gg_core.button_pressed (button_mapping[button]);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        var gg_core = runner.core as Hs.GameGearCore;

        if (button in button_mapping)
            gg_core.button_released (button_mapping[button]);
    }
}
