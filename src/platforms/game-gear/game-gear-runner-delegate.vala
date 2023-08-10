// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameGearRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.GameGearButton> key_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.GameGearButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]    = Hs.GameGearButton.UP;
        key_mapping[Linux.Input.KEY_DOWN]  = Hs.GameGearButton.DOWN;
        key_mapping[Linux.Input.KEY_LEFT]  = Hs.GameGearButton.LEFT;
        key_mapping[Linux.Input.KEY_RIGHT] = Hs.GameGearButton.RIGHT;
        key_mapping[Linux.Input.KEY_S]     = Hs.GameGearButton.ONE;
        key_mapping[Linux.Input.KEY_D]     = Hs.GameGearButton.TWO;
        key_mapping[Linux.Input.KEY_ENTER] = Hs.GameGearButton.START;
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
}
