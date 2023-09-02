// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NeoGeoPocketInputHandler : InputHandler {
    public override void poll_input () {
        NeoGeoPocketInputData data = {};
        if (!get_input_data (&data))
            return;

        var ngp_core = core as Hs.NeoGeoPocketCore;

        for (int btn = 0; btn < Hs.NEO_GEO_POCKET_N_BUTTONS; btn++) {
            if (data.buttons[btn])
                ngp_core.button_pressed (btn);
            else
                ngp_core.button_released (btn);
        }
    }
}
