// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.PcEngine.RunnerDelegate : Highscore.RunnerDelegate {
    private Hs.PcEnginePadMode pad_modes[Hs.PC_ENGINE_MAX_PLAYERS];

    private void set_pad_mode (uint player, Hs.PcEnginePadMode pad_mode) {
        if (pad_modes[player] == pad_mode)
            return;

        pad_modes[player] = pad_mode;

        runner.input_buffer.modify_input_state (state => {
            state->pc_engine.pad_mode[player] = pad_mode;
        });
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

    public void toggle_pad_mode (uint player) {
        if (pad_modes[player] == TWO_BUTTONS)
            set_pad_mode (player, SIX_BUTTONS);
        else
            set_pad_mode (player, TWO_BUTTONS);
    }
}
