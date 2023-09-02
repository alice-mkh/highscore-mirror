// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameGearInputHandler : InputHandler {
    public override void poll_input () {
        GameGearInputData data = {};
        if (!get_input_data (&data))
            return;

        var gg_core = core as Hs.GameGearCore;

        for (int btn = 0; btn < Hs.GAME_GEAR_N_BUTTONS; btn++) {
            if (data.buttons[btn])
                gg_core.button_pressed (btn);
            else
                gg_core.button_released (btn);
        }
    }
}
