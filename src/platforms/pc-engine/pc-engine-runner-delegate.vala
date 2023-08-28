// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.PcEngineRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.PcEngineButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.PcEngineButton> button_mapping;

    construct {
        key_mapping = new HashTable<int, Hs.PcEngineButton> (direct_hash, direct_equal);
        key_mapping[Linux.Input.KEY_UP]        = UP;
        key_mapping[Linux.Input.KEY_DOWN]      = DOWN;
        key_mapping[Linux.Input.KEY_LEFT]      = LEFT;
        key_mapping[Linux.Input.KEY_RIGHT]     = RIGHT;
        key_mapping[Linux.Input.KEY_D]         = I;
        key_mapping[Linux.Input.KEY_S]         = II;
        key_mapping[Linux.Input.KEY_A]         = III;
        key_mapping[Linux.Input.KEY_Q]         = IV;
        key_mapping[Linux.Input.KEY_W]         = V;
        key_mapping[Linux.Input.KEY_E]         = VI;
        key_mapping[Linux.Input.KEY_ENTER]     = RUN;
        key_mapping[Linux.Input.KEY_BACKSPACE] = SELECT;

        button_mapping = new HashTable<Gamepad.Button, Hs.PcEngineButton> (direct_hash, direct_equal);
        button_mapping[Gamepad.Button.UP]     = UP;
        button_mapping[Gamepad.Button.DOWN]   = DOWN;
        button_mapping[Gamepad.Button.LEFT]   = LEFT;
        button_mapping[Gamepad.Button.RIGHT]  = RIGHT;
        button_mapping[Gamepad.Button.EAST]   = I;
        button_mapping[Gamepad.Button.SOUTH]  = II;
        button_mapping[Gamepad.Button.WEST]   = III;
        button_mapping[Gamepad.Button.NORTH]  = IV;
        button_mapping[Gamepad.Button.L]      = V;
        button_mapping[Gamepad.Button.R]      = VI;
        button_mapping[Gamepad.Button.START]  = RUN;
        button_mapping[Gamepad.Button.SELECT] = SELECT;
    }

    public override bool key_pressed (int keycode) {
        var pce_core = runner.core as Hs.PcEngineCore;

        if (keycode in key_mapping) {
            pce_core.button_pressed (0, key_mapping[keycode]);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        var pce_core = runner.core as Hs.PcEngineCore;

        if (keycode in key_mapping) {
            pce_core.button_released (0, key_mapping[keycode]);
            return;
        }

        if (keycode == Linux.Input.KEY_M) {
            var mode = pce_core.get_pad_mode (0);
            if (mode == TWO_BUTTONS)
                pce_core.set_pad_mode (0, SIX_BUTTONS);
            else
                pce_core.set_pad_mode (0, TWO_BUTTONS);
        }
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        var pce_core = runner.core as Hs.PcEngineCore;

        if (button in button_mapping)
            pce_core.button_pressed (0, button_mapping[button]);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        var pce_core = runner.core as Hs.PcEngineCore;

        if (button in button_mapping)
            pce_core.button_released (0, button_mapping[button]);

        if (button == L2) {
            var mode = pce_core.get_pad_mode (0);
            if (mode == TWO_BUTTONS)
                pce_core.set_pad_mode (0, SIX_BUTTONS);
            else
                pce_core.set_pad_mode (0, TWO_BUTTONS);
        }
    }

    public override void after_reset () {
        var pce_core = runner.core as Hs.PcEngineCore;

        for (int i = 0; i < pce_core.get_max_players (); i++)
            pce_core.set_pad_mode (i, TWO_BUTTONS);
    }

    public override void save_state (KeyFile metadata) throws Error {
        var pce_core = runner.core as Hs.PcEngineCore;

        for (int i = 0; i < pce_core.get_max_players (); i++) {
            var mode = pce_core.get_pad_mode (i);

            switch (mode) {
                case TWO_BUTTONS:
                    metadata.set_integer ("PC Engine", @"Pad Mode $(i + 1)", 2);
                    break;
                case SIX_BUTTONS:
                    metadata.set_integer ("PC Engine", @"Pad Mode $(i + 1)", 6);
                    break;
                default:
                    assert_not_reached ();
            }
        }
    }

    public override void load_state (KeyFile metadata) throws Error {
        var pce_core = runner.core as Hs.PcEngineCore;

        for (int i = 0; i < pce_core.get_max_players (); i++) {
            int buttons;

            try {
                buttons = metadata.get_integer ("PC Engine", @"Pad Mode $(i + 1)");
            } catch (KeyFileError e) {
                buttons = 2;
            }

            switch (buttons) {
                case 2:
                    pce_core.set_pad_mode (i, TWO_BUTTONS);
                    break;
                case 6:
                    pce_core.set_pad_mode (i, SIX_BUTTONS);
                    break;
                default:
                    warning ("Unsupported PC Engine pad mode: %d", buttons);
                    break;
            }
        }
    }
}
