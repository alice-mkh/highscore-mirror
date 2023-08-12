// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoyRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.GameBoyButton> key_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.GameBoyButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP] = Hs.GameBoyButton.UP;
        key_mapping[Linux.Input.KEY_DOWN] = Hs.GameBoyButton.DOWN;
        key_mapping[Linux.Input.KEY_LEFT] = Hs.GameBoyButton.LEFT;
        key_mapping[Linux.Input.KEY_RIGHT] = Hs.GameBoyButton.RIGHT;
        key_mapping[Linux.Input.KEY_S] = Hs.GameBoyButton.B;
        key_mapping[Linux.Input.KEY_D] = Hs.GameBoyButton.A;
        key_mapping[Linux.Input.KEY_ENTER] = Hs.GameBoyButton.START;
        key_mapping[Linux.Input.KEY_BACKSPACE] = Hs.GameBoyButton.SELECT;
    }

    public override void setup () {
        var gb_core = runner.core as Hs.GameBoyCore;

        gb_core.set_model (AUTO_PREFER_GBC);
    }

    public override bool key_pressed (int keycode) {
        var gb_core = runner.core as Hs.GameBoyCore;

        if (keycode in key_mapping) {
            gb_core.button_pressed (key_mapping[keycode]);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var gb_core = runner.core as Hs.GameBoyCore;

        if (keycode in key_mapping)
            gb_core.button_released (key_mapping[keycode]);
    }
}
