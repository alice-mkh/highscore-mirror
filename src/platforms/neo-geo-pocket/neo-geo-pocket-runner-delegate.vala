// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NeoGeoPocketRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.NeoGeoPocketButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.NeoGeoPocketButton> button_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.NeoGeoPocketButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]        = UP;
        key_mapping[Linux.Input.KEY_DOWN]      = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]      = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT]     = RIGHT;
        key_mapping[Linux.Input.KEY_S]         = A;
        key_mapping[Linux.Input.KEY_D]         = B;
        key_mapping[Linux.Input.KEY_ENTER]     = OPTION;

        button_mapping = new HashTable<Gamepad.Button, Hs.NeoGeoPocketButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]     = UP;
        button_mapping[Gamepad.Button.DOWN]   = DOWN;
        button_mapping[Gamepad.Button.LEFT]   = LEFT;
        button_mapping[Gamepad.Button.RIGHT]  = RIGHT;
        button_mapping[Gamepad.Button.SOUTH]  = A;
        button_mapping[Gamepad.Button.EAST]   = B;
        button_mapping[Gamepad.Button.START]  = OPTION;
    }

    public override bool key_pressed (int keycode) {
        var ngp_core = runner.core as Hs.NeoGeoPocketCore;

        if (keycode in key_mapping) {
            ngp_core.button_pressed (key_mapping[keycode]);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var ngp_core = runner.core as Hs.NeoGeoPocketCore;

        if (keycode in key_mapping)
            ngp_core.button_released (key_mapping[keycode]);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        var ngp_core = runner.core as Hs.NeoGeoPocketCore;

        if (button in button_mapping)
            ngp_core.button_pressed (button_mapping[button]);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        var ngp_core = runner.core as Hs.NeoGeoPocketCore;

        if (button in button_mapping)
            ngp_core.button_released (button_mapping[button]);
    }
}
