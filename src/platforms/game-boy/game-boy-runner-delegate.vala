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

        Hs.GameBoyModel model;
        int[] palette;

        if (gb_game.header.supports_gbc) {
            if (gb_game.is_gba_enhanced ())
                model = GAME_BOY_ADVANCE;
            else
                model = GAME_BOY_COLOR;

            palette = GameBoyPalette.DEFAULT_GBC_PALETTE.get_colors ();
        } else if (gb_game.header.supports_sgb) {
            if (gb_game.is_sgb2_enhanced ())
                model = SUPER_GAME_BOY_2;
            else
                model = SUPER_GAME_BOY;

            palette = GameBoyPalette.DEFAULT_SGB_PALETTE.get_colors ();
        } else {
            model = GAME_BOY;

            var gbc_palette = gb_game.get_special_gbc_palette ();
            var sgb_palette = gb_game.get_special_sgb_palette ();

            if (gbc_palette != null)
                palette = gbc_palette.get_colors ();
            else if (sgb_palette != null)
                palette = sgb_palette.get_colors ();
            else
                palette = GameBoyPalette.GRAYSCALE;
        }

        gb_core.set_model (model);
        gb_core.set_palette (palette);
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
