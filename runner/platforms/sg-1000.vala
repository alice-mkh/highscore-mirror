// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Sg1000InputHandler : InputHandler {
    public override void poll_input () {
        Sg1000InputData data = {};
        if (!get_input_data (&data))
            return;

        var sg1000_core = core as Hs.Sg1000Core;
        uint n_players = sg1000_core.get_players ();

        for (int player = 0; player < n_players; player++) {
            for (int btn = 0; btn < Hs.SG1000_N_BUTTONS; btn++) {
                if (data.buttons[data.get_button_index (player, btn)])
                    sg1000_core.button_pressed (player, btn);
                else
                    sg1000_core.button_released (player, btn);
            }
        }

        if (data.pause_button)
            sg1000_core.pause_pressed ();
        else
            sg1000_core.pause_released ();
    }
}
