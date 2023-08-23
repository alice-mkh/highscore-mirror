// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.MasterSystemRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.MasterSystemButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.MasterSystemButton> button_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.MasterSystemButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]    = UP;
        key_mapping[Linux.Input.KEY_DOWN]  = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]  = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT] = RIGHT;
        key_mapping[Linux.Input.KEY_S]     = ONE;
        key_mapping[Linux.Input.KEY_D]     = TWO;

        button_mapping = new HashTable<Gamepad.Button, Hs.MasterSystemButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.DPAD_UP]     = UP;
        button_mapping[Gamepad.Button.DPAD_DOWN]   = DOWN;
        button_mapping[Gamepad.Button.DPAD_LEFT]   = LEFT;
        button_mapping[Gamepad.Button.DPAD_RIGHT]  = RIGHT;
        button_mapping[Gamepad.Button.FACE_BOTTOM] = ONE;
        button_mapping[Gamepad.Button.FACE_RIGHT]  = TWO;
    }

    public override bool key_pressed (int keycode) {
        var ms_core = runner.core as Hs.MasterSystemCore;

        if (keycode in key_mapping) {
            ms_core.button_pressed (0, key_mapping[keycode]);
            return true;
        }

        if (keycode == Linux.Input.KEY_ENTER) {
            ms_core.pause_pressed ();
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var ms_core = runner.core as Hs.MasterSystemCore;

        if (keycode in key_mapping) {
            ms_core.button_released (0, key_mapping[keycode]);
            return;
        }

        if (keycode == Linux.Input.KEY_ENTER)
            ms_core.pause_released ();
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        var ms_core = runner.core as Hs.MasterSystemCore;

        if (button in button_mapping)
            ms_core.button_pressed (0, button_mapping[button]);

        if (button == START)
            ms_core.pause_pressed ();
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        var ms_core = runner.core as Hs.MasterSystemCore;

        if (button in button_mapping)
            ms_core.button_released (0, button_mapping[button]);

        if (button == START)
            ms_core.pause_released ();
    }
}
