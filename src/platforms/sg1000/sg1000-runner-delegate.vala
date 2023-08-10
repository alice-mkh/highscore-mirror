// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Sg1000RunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.Sg1000Button> key_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.Sg1000Button> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]    = Hs.Sg1000Button.UP;
        key_mapping[Linux.Input.KEY_DOWN]  = Hs.Sg1000Button.DOWN;
        key_mapping[Linux.Input.KEY_LEFT]  = Hs.Sg1000Button.LEFT;
        key_mapping[Linux.Input.KEY_RIGHT] = Hs.Sg1000Button.RIGHT;
        key_mapping[Linux.Input.KEY_S]     = Hs.Sg1000Button.ONE;
        key_mapping[Linux.Input.KEY_D]     = Hs.Sg1000Button.TWO;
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
}
