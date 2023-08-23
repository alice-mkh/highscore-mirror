// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoyRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.GameBoyButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.GameBoyButton> button_mapping;

    private Hs.GameBoyModel model;
    private GameBoyPaletteSwitcher? switcher;

    construct {
        key_mapping = new HashTable<int, Hs.GameBoyButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]        = UP;
        key_mapping[Linux.Input.KEY_DOWN]      = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]      = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT]     = RIGHT;
        key_mapping[Linux.Input.KEY_S]         = B;
        key_mapping[Linux.Input.KEY_D]         = A;
        key_mapping[Linux.Input.KEY_ENTER]     = START;
        key_mapping[Linux.Input.KEY_BACKSPACE] = SELECT;

        button_mapping = new HashTable<Gamepad.Button, Hs.GameBoyButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.DPAD_UP]     = UP;
        button_mapping[Gamepad.Button.DPAD_DOWN]   = DOWN;
        button_mapping[Gamepad.Button.DPAD_LEFT]   = LEFT;
        button_mapping[Gamepad.Button.DPAD_RIGHT]  = RIGHT;
        button_mapping[Gamepad.Button.FACE_BOTTOM] = B;
        button_mapping[Gamepad.Button.FACE_RIGHT]  = A;
        button_mapping[Gamepad.Button.START]       = START;
        button_mapping[Gamepad.Button.SELECT]      = SELECT;

        var gb_game = runner.game as GameBoyGame;

        switcher = new GameBoyPaletteSwitcher (gb_game);

        switcher.notify["palette"].connect (() => {
            var gb_core = runner.core as Hs.GameBoyCore;

            gb_core.set_palette (switcher.get_colors ());
        });
    }

    public override void before_reset () {
        var gb_core = runner.core as Hs.GameBoyCore;
        var gb_game = runner.game as GameBoyGame;

        if (gb_game.header.supports_gbc) {
            if (gb_game.is_gba_enhanced ())
                model = GAME_BOY_ADVANCE;
            else
                model = GAME_BOY_COLOR;

            gb_core.set_palette (GameBoyPalette.DEFAULT_GBC_PALETTE.get_colors ());

            switcher.visible = false;
        } else if (gb_game.header.supports_sgb) {
            if (gb_game.is_sgb2_enhanced ())
                model = SUPER_GAME_BOY_2;
            else
                model = SUPER_GAME_BOY;

            var sgb_palette = gb_game.get_special_sgb_palette ();
            if (sgb_palette == null)
                sgb_palette = GameBoyPalette.DEFAULT_SGB_PALETTE;

            gb_core.set_palette (sgb_palette.get_colors ());

            switcher.visible = false;
        } else {
            model = GAME_BOY;

            var gbc_palette = gb_game.get_special_gbc_palette ();
            var sgb_palette = gb_game.get_special_sgb_palette ();
            string palette;

            if (gbc_palette != null)
                palette = "gbc-special";
            else if (sgb_palette != null)
                palette = "sgb-special";
            else
                palette = "grayscale";

            switcher.palette = palette;
            switcher.visible = true;
        }

        gb_core.set_model (model);
    }

    public override void save_state (KeyFile metadata) throws Error {
        switch (model) {
            case GAME_BOY:
                metadata.set_string ("Game Boy", "Model", "Game Boy");
                break;
            case GAME_BOY_POCKET:
                metadata.set_string ("Game Boy", "Model", "Game Boy Pocket");
                break;
            case GAME_BOY_COLOR:
                metadata.set_string ("Game Boy", "Model", "Game Boy Color");
                break;
            case GAME_BOY_ADVANCE:
                metadata.set_string ("Game Boy", "Model", "Game Boy Advance");
                break;
            case SUPER_GAME_BOY:
                metadata.set_string ("Game Boy", "Model", "Super Game Boy");
                break;
            case SUPER_GAME_BOY_2:
                metadata.set_string ("Game Boy", "Model", "Super Game Boy 2");
                break;
        }

        if (model == GAME_BOY || model == GAME_BOY_POCKET)
            metadata.set_string ("Game Boy", "Palette", switcher.palette);
    }

    public override void load_state (KeyFile metadata) throws Error {
        var gb_game = runner.game as GameBoyGame;
        var gb_core = runner.core as Hs.GameBoyCore;
        var model_str = metadata.get_string ("Game Boy", "Model");

        if (model_str == "Game Boy") {
            model = GAME_BOY;
        } else if (model_str == "Game Boy Pocket") {
            model = GAME_BOY_POCKET;
        } else if (model_str == "Game Boy Color") {
            model = GAME_BOY_COLOR;
        } else if (model_str == "Game Boy Advance") {
            model = GAME_BOY_ADVANCE;
        } else if (model_str == "Super Game Boy") {
            model = SUPER_GAME_BOY;
        } else if (model_str == "Super Game Boy 2") {
            model = SUPER_GAME_BOY_2;
        } else {
            model = GAME_BOY;
            critical ("Unknown Game Boy model: %s", model_str);
        }

        gb_core.set_model (model);

        if (model == SUPER_GAME_BOY || model == SUPER_GAME_BOY_2) {
            var sgb_palette = gb_game.get_special_sgb_palette ();
            if (sgb_palette == null)
                sgb_palette = GameBoyPalette.DEFAULT_SGB_PALETTE;

            gb_core.set_palette (sgb_palette.get_colors ());
        }

        if (model == GAME_BOY_COLOR || model == GAME_BOY_ADVANCE)
            gb_core.set_palette (GameBoyPalette.DEFAULT_GBC_PALETTE.get_colors ());

        if (model == GAME_BOY || model == GAME_BOY_POCKET) {
            var palette = "grayscale";

            if (metadata.has_key ("Game Boy", "Palette"))
                palette = metadata.get_string ("Game Boy", "Palette");

            switcher.palette = palette;
            switcher.visible = true;
        } else {
            switcher.visible = false;
        }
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

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        var gb_core = runner.core as Hs.GameBoyCore;

        if (button in button_mapping)
            gb_core.button_pressed (button_mapping[button]);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        var gb_core = runner.core as Hs.GameBoyCore;

        if (button in button_mapping)
            gb_core.button_released (button_mapping[button]);
    }

    public override Gtk.Widget? get_header_widget () {
        return switcher;
    }
}
