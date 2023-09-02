// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.MasterSystemInputHandler : InputHandler {
    public override void poll_input () {
        MasterSystemInputData data = {};
        if (!get_input_data (&data))
            return;

        var sms_core = core as Hs.MasterSystemCore;
        uint n_players = sms_core.get_players ();

        for (int player = 0; player < n_players; player++) {
            for (int btn = 0; btn < Hs.MASTER_SYSTEM_N_BUTTONS; btn++) {
                if (data.buttons[data.get_button_index (player, btn)])
                    sms_core.button_pressed (player, btn);
                else
                    sms_core.button_released (player, btn);
            }
        }

        if (data.pause_button)
            sms_core.pause_pressed ();
        else
            sms_core.pause_released ();
    }
}
