// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.SuperNesInputHandler : InputHandler {
    public override void poll_input () {
        SuperNesInputData data = {};
        if (!get_input_data (&data))
            return;

        var snes_core = core as Hs.SuperNesCore;
        uint n_players = snes_core.get_players ();

        for (int player = 0; player < n_players; player++) {
            for (int btn = 0; btn < Hs.SUPER_NES_N_BUTTONS; btn++) {
                if (data.buttons[data.get_button_index (player, btn)])
                    snes_core.button_pressed (player, btn);
                else
                    snes_core.button_released (player, btn);
            }
        }
    }
}
