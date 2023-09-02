// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoyInputHandler : InputHandler {
    public override void poll_input () {
        GameBoyInputData data = {};
        if (!get_input_data (&data))
            return;

        var gb_core = core as Hs.GameBoyCore;

        for (int btn = 0; btn < Hs.GAME_BOY_N_BUTTONS; btn++) {
            if (data.buttons[btn])
                gb_core.button_pressed (btn);
            else
                gb_core.button_released (btn);
        }
    }
}

[DBus (name = "org.gnome.World.Highscore2.Runner")]
public class Highscore.GameBoyServer : PlatformServer {
    public async void set_model (Hs.GameBoyModel model) throws Error {
        var gb_core = core as Hs.GameBoyCore;
        gb_core.set_model (model);
    }

    public async void set_palette (int[] colors) throws Error {
        var gb_core = core as Hs.GameBoyCore;
        gb_core.set_palette (colors);
    }

    public async void set_show_sgb_borders (bool show_borders) throws Error {
        var gb_core = core as Hs.GameBoyCore;
        gb_core.set_show_sgb_borders (show_borders);
    }
}
