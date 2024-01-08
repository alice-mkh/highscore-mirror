// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoy.RunnerDelegate : Highscore.RunnerDelegate {
    private HashTable<int, Hs.GameBoyButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.GameBoyButton> button_mapping;

    private Hs.GameBoyModel model;

    public bool has_palettes { get; private set; }
    public string? palette { get; set; }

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
        button_mapping[Gamepad.Button.UP]     = UP;
        button_mapping[Gamepad.Button.DOWN]   = DOWN;
        button_mapping[Gamepad.Button.LEFT]   = LEFT;
        button_mapping[Gamepad.Button.RIGHT]  = RIGHT;
        button_mapping[Gamepad.Button.SOUTH]  = B;
        button_mapping[Gamepad.Button.EAST]   = A;
        button_mapping[Gamepad.Button.START]  = START;
        button_mapping[Gamepad.Button.SELECT] = SELECT;

        notify["palette"].connect (() => {
            var gb_proxy = runner.platform_proxy as Proxy;
            var metadata = runner.game.metadata as Metadata;

            var colors = parse_palette_with_overrides (metadata, palette);

            gb_proxy.set_palette.begin (colors);
        });
    }

    private static int[] parse_palette_with_overrides (Metadata metadata, string str) {
        if (str == "gbc-special") {
            var palette = metadata.get_special_gbc_palette ();

            if (palette == null)
                palette = Palette.DEFAULT_GBC_PALETTE.get_palette ();

            return palette.get_colors ();
        }

        if (str == "sgb-special") {
            var palette = metadata.get_special_sgb_palette ();

            if (palette == null)
                palette = Palette.DEFAULT_SGB_PALETTE;

            return palette.get_colors ();
        }

        int[] colors;
        Palette.parse (str, out colors);

        return colors;
    }

    public override async void before_reset () throws Error {
        var gb_proxy = runner.platform_proxy as Proxy;
        var metadata = runner.game.metadata as Metadata;

        if (metadata.supports_gbc) {
            if (metadata.is_gba_enhanced ())
                model = GAME_BOY_ADVANCE;
            else
                model = GAME_BOY_COLOR;

            yield gb_proxy.set_palette (Palette.DEFAULT_GBC_PALETTE.get_colors ());

            has_palettes = false;
        } else if (metadata.supports_sgb) {
            if (metadata.is_sgb2_enhanced ())
                model = SUPER_GAME_BOY_2;
            else
                model = SUPER_GAME_BOY;

            var sgb_palette = metadata.get_special_sgb_palette ();
            if (sgb_palette == null)
                sgb_palette = Palette.DEFAULT_SGB_PALETTE;

            yield gb_proxy.set_palette (sgb_palette.get_colors ());

            has_palettes = false;
        } else {
            model = GAME_BOY;

            var gbc_palette = metadata.get_special_gbc_palette ();
            var sgb_palette = metadata.get_special_sgb_palette ();

            if (gbc_palette != null)
                palette = "gbc-special";
            else if (sgb_palette != null)
                palette = "sgb-special";
            else
                palette = "grayscale";

            has_palettes = true;
        }

        yield gb_proxy.set_model (model);
    }

    public override async void save_state (KeyFile metadata) throws Error {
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
            metadata.set_string ("Game Boy", "Palette", palette);
    }

    public override async void load_state (KeyFile metadata) throws Error {
        var game_metadata = runner.game.metadata as Metadata;
        var gb_proxy = runner.platform_proxy as Proxy;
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

        yield gb_proxy.set_model (model);

        if (model == SUPER_GAME_BOY || model == SUPER_GAME_BOY_2) {
            var sgb_palette = game_metadata.get_special_sgb_palette ();
            if (sgb_palette == null)
                sgb_palette = Palette.DEFAULT_SGB_PALETTE;

            yield gb_proxy.set_palette (sgb_palette.get_colors ());
        }

        if (model == GAME_BOY_COLOR || model == GAME_BOY_ADVANCE)
            yield gb_proxy.set_palette (Palette.DEFAULT_GBC_PALETTE.get_colors ());

        if (model == GAME_BOY || model == GAME_BOY_POCKET) {
            palette = "grayscale";

            if (metadata.has_key ("Game Boy", "Palette"))
                palette = metadata.get_string ("Game Boy", "Palette");

            has_palettes = true;
        } else {
            has_palettes = false;
        }
    }

    private void set_button_state (Hs.GameBoyButton button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->game_boy.buttons, button, pressed);
        });
    }

    public override bool key_pressed (int keycode) {
        if (keycode in key_mapping) {
            set_button_state (key_mapping[keycode], true);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        if (keycode in key_mapping)
            set_button_state (key_mapping[keycode], false);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (button_mapping[button], true);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (button_mapping[button], false);
    }

    public override Gtk.Widget? create_header_widget () {
        var metadata = runner.game.metadata as Metadata;
        var switcher = new PaletteSwitcher (metadata);

        bind_property ("has-palettes", switcher, "visible", SYNC_CREATE);
        bind_property ("palette", switcher, "palette", SYNC_CREATE | BIDIRECTIONAL);

        return switcher;
    }
}
