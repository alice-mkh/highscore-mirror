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
        var gb_game = runner.game as GameBoyGame;

        var gbc_palette = gb_game.get_special_gbc_palette ();
        var sgb_palette = gb_game.get_special_sgb_palette ();

        Hs.GameBoyModel model;
        int[] palette;

        if (gb_game.header.supports_gbc) {
            if (gb_game.is_gba_enhanced ())
                model = GAME_BOY_ADVANCE;
            else
                model = GAME_BOY_COLOR;
            palette = GameBoyPalette.get_default_gbc_palette ();
        } else if (gb_game.header.supports_sgb) {
            if (gb_game.is_sgb2_enhanced ())
                model = SUPER_GAME_BOY_2;
            else
                model = SUPER_GAME_BOY;
            palette = GameBoyPalette.get_default_sgb_palette ();
        } else if (gbc_palette != null) {
            model = GAME_BOY_COLOR;
            palette = gbc_palette;
        } else if (sgb_palette != null) {
            model = SUPER_GAME_BOY;
            palette = sgb_palette;
        } else {
            model = GAME_BOY;
            palette = GameBoyPalette.GRAYSCALE;
        }

        gb_core.set_model (model);
        gb_core.set_palette (palette);
        gb_core.set_enable_sgb_border (gb_game.header.supports_sgb);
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
