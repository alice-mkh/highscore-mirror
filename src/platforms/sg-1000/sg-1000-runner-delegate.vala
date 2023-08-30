// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Sg1000RunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.Sg1000Button> key_mapping;
    private HashTable<Gamepad.Button, Hs.Sg1000Button> button_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.Sg1000Button> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]    = UP;
        key_mapping[Linux.Input.KEY_DOWN]  = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]  = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT] = RIGHT;
        key_mapping[Linux.Input.KEY_S]     = ONE;
        key_mapping[Linux.Input.KEY_D]     = TWO;

        button_mapping = new HashTable<Gamepad.Button, Hs.Sg1000Button> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]    = UP;
        button_mapping[Gamepad.Button.DOWN]  = DOWN;
        button_mapping[Gamepad.Button.LEFT]  = LEFT;
        button_mapping[Gamepad.Button.RIGHT] = RIGHT;
        button_mapping[Gamepad.Button.SOUTH] = ONE;
        button_mapping[Gamepad.Button.EAST]  = TWO;
    }

    public override bool key_pressed (int keycode) {
        var sg1000_core = runner.core as Hs.Sg1000Core;

        if (keycode in key_mapping) {
            sg1000_core.button_pressed (0, key_mapping[keycode]);
            return true;
        }

        if (keycode == Linux.Input.KEY_ENTER) {
            sg1000_core.pause_pressed ();
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var sg1000_core = runner.core as Hs.Sg1000Core;

        if (keycode in key_mapping) {
            sg1000_core.button_released (0, key_mapping[keycode]);
            return;
        }

        if (keycode == Linux.Input.KEY_ENTER)
            sg1000_core.pause_released ();
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        var sg1000_core = runner.core as Hs.Sg1000Core;

        if (button in button_mapping)
            sg1000_core.button_pressed (0, button_mapping[button]);

        if (button == START)
            sg1000_core.pause_pressed ();
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        var sg1000_core = runner.core as Hs.Sg1000Core;

        if (button in button_mapping)
            sg1000_core.button_released (0, button_mapping[button]);

        if (button == START)
            sg1000_core.pause_released ();
    }
}
