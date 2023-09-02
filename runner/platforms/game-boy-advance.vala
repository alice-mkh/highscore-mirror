// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoyAdvanceInputHandler : InputHandler {
    public override void poll_input () {
        GameBoyAdvanceInputData data = {};
        if (!get_input_data (&data))
            return;

        var gba_core = core as Hs.GameBoyAdvanceCore;

        for (int btn = 0; btn < Hs.GAME_BOY_ADVANCE_N_BUTTONS; btn++) {
            if (data.buttons[btn])
                gba_core.button_pressed (btn);
            else
                gba_core.button_released (btn);
        }
    }
}
