// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.PcEngineInputHandler : InputHandler {
    public override void poll_input () {
        PcEngineInputData data = {};
        if (!get_input_data (&data))
            return;

        var pce_core = core as Hs.PcEngineCore;
        uint n_players = pce_core.get_players ();

        for (int player = 0; player < n_players; player++) {
            for (int btn = 0; btn < Hs.PC_ENGINE_N_BUTTONS; btn++) {
                if (data.buttons[data.get_button_index (player, btn)])
                    pce_core.button_pressed (player, btn);
                else
                    pce_core.button_released (player, btn);
            }

            pce_core.set_pad_mode (player, data.pad_modes[player]);
        }
    }
}
