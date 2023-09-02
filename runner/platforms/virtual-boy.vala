// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.VirtualBoyInputHandler : InputHandler {
    public override void poll_input () {
        VirtualBoyInputData data = {};
        if (!get_input_data (&data))
            return;

        var vb_core = core as Hs.VirtualBoyCore;

        for (int btn = 0; btn < Hs.VIRTUAL_BOY_N_BUTTONS; btn++) {
            if (data.buttons[btn])
                vb_core.button_pressed (btn);
            else
                vb_core.button_released (btn);
        }
    }
}
