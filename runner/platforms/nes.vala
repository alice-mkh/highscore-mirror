// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.NesInputHandler : InputHandler {
    public override void poll_input () {
        NesInputData data = {};
        if (!get_input_data (&data))
            return;

        var nes_core = core as Hs.NesCore;
        uint n_players = nes_core.get_players ();

        for (int player = 0; player < n_players; player++) {
            for (int btn = 0; btn < Hs.NES_N_BUTTONS; btn++) {
                if (data.buttons[data.get_button_index (player, btn)])
                    nes_core.button_pressed (player, btn);
                else
                    nes_core.button_released (player, btn);
            }
        }

        nes_core.set_mic_level (data.mic_level);

        if (data.zapper_pressed)
            nes_core.zapper_pressed (data.zapper_x, data.zapper_y);
        else
            nes_core.zapper_released ();
    }
}

[DBus (name = "org.gnome.World.Highscore2.Runner")]
public class Highscore.NesServer : PlatformServer {
    public async uint get_players () throws Error {
        var nes_core = core as Hs.NesCore;
        return nes_core.get_players ();
    }

    public async bool get_has_mic () throws Error {
        var nes_core = core as Hs.NesCore;
        return nes_core.get_has_mic ();
    }

    public async Hs.NesAccessory get_accessory () throws Error {
        var nes_core = core as Hs.NesCore;
        return nes_core.get_accessory ();
    }
}
