// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.MasterSystemRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.MasterSystemButton> key_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.MasterSystemButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]    = Hs.MasterSystemButton.UP;
        key_mapping[Linux.Input.KEY_DOWN]  = Hs.MasterSystemButton.DOWN;
        key_mapping[Linux.Input.KEY_LEFT]  = Hs.MasterSystemButton.LEFT;
        key_mapping[Linux.Input.KEY_RIGHT] = Hs.MasterSystemButton.RIGHT;
        key_mapping[Linux.Input.KEY_S]     = Hs.MasterSystemButton.ONE;
        key_mapping[Linux.Input.KEY_D]     = Hs.MasterSystemButton.TWO;
        key_mapping[Linux.Input.KEY_ENTER] = Hs.MasterSystemButton.START;
    }

    public override bool key_pressed (int keycode) {
        if (keycode in key_mapping) {
            runner.core.button_pressed (1, key_mapping[keycode]);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        if (keycode in key_mapping)
            runner.core.button_released (1, key_mapping[keycode]);
    }
}
