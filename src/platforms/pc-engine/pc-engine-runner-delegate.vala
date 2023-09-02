// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.PcEngineRunnerDelegate : RunnerDelegate {
    private HashTable<int, Hs.PcEngineButton> key_mapping;
    private HashTable<Gamepad.Button, Hs.PcEngineButton> button_mapping;

    private Hs.PcEnginePadMode[] pad_modes;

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

        pad_modes = new Hs.PcEnginePadMode [Hs.PC_ENGINE_MAX_PLAYERS];
    }

    private void set_button_state (uint player, Hs.PcEngineButton button, bool pressed) {
        PcEngineInputData* input_data = runner.input_buffer.get_input_data ();

        runner.input_buffer.lock ();
        input_data->buttons[
            input_data->get_button_index (player, button)
        ] = pressed;
        runner.input_buffer.invalidate ();
        runner.input_buffer.unlock ();
    }

    private void set_pad_mode (uint player, Hs.PcEnginePadMode pad_mode) {
        PcEngineInputData* input_data = runner.input_buffer.get_input_data ();

        pad_modes[player] = pad_mode;

        runner.input_buffer.lock ();
        input_data->pad_modes[player] = pad_mode;
        runner.input_buffer.invalidate ();
        runner.input_buffer.unlock ();
    }

    private void toggle_pad_mode (uint player) {
        if (pad_modes[player] == TWO_BUTTONS)
            set_pad_mode (player, SIX_BUTTONS);
        else
            set_pad_mode (player, TWO_BUTTONS);
    }

    public override bool key_pressed (int keycode) {
        if (keycode in key_mapping) {
            set_button_state (0, key_mapping[keycode], true);
            return true;
        }

        return false;
    }

    public override void key_released (int keycode) {
        if (keycode in key_mapping) {
            set_button_state (0, key_mapping[keycode], false);
            return;
        }

        if (keycode == Linux.Input.KEY_M)
            toggle_pad_mode (0);
    }

    public override void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (0, button_mapping[button], true);
    }

    public override void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {
        if (button in button_mapping)
            set_button_state (0, button_mapping[button], false);

        if (button == L2)
            toggle_pad_mode (0);
    }

    public override async void after_reset () throws Error {
        for (int i = 0; i < Hs.PC_ENGINE_MAX_PLAYERS; i++)
            set_pad_mode (i, TWO_BUTTONS);
    }

    public override async void save_state (KeyFile metadata) throws Error {
        for (int i = 0; i < Hs.PC_ENGINE_MAX_PLAYERS; i++) {
            var mode = pad_modes[i];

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

    public override async void load_state (KeyFile metadata) throws Error {
        for (int i = 0; i < Hs.PC_ENGINE_MAX_PLAYERS; i++) {
            int buttons;

            try {
                buttons = metadata.get_integer ("PC Engine", @"Pad Mode $(i + 1)");
            } catch (KeyFileError e) {
                buttons = 2;
            }

            switch (buttons) {
                case 2:
                    set_pad_mode (i, TWO_BUTTONS);
                    break;
                case 6:
                    set_pad_mode (i, SIX_BUTTONS);
                    break;
                default:
                    warning ("Unsupported PC Engine pad mode: %d", buttons);
                    break;
            }
        }
    }
}
