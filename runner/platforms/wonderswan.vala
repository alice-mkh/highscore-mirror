// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.WonderSwanInputHandler : InputHandler {
    public override void poll_input () {
        WonderSwanInputData data = {};
        if (!get_input_data (&data))
            return;

        var ws_core = core as Hs.WonderSwanCore;

        for (int btn = 0; btn < Hs.WONDERSWAN_N_BUTTONS; btn++) {
            if (data.buttons[btn])
                ws_core.button_pressed (btn);
            else
                ws_core.button_released (btn);
        }
    }
}
