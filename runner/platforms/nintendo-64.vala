// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Nintendo64InputHandler : InputHandler {
    public override void poll_input () {
        Nintendo64InputData data = {};
        if (!get_input_data (&data))
            return;

        var n64_core = core as Hs.Nintendo64Core;
        uint n_players = n64_core.get_players ();

        for (int player = 0; player < n_players; player++) {
            for (int btn = 0; btn < Hs.NINTENDO_64_N_BUTTONS; btn++) {
                if (data.buttons[data.get_button_index (player, btn)])
                    n64_core.button_pressed (player, btn);
                else
                    n64_core.button_released (player, btn);
            }

            n64_core.control_stick_moved (
                player,
                data.control_stick_x[player],
                data.control_stick_y[player]
            );
        }
    }
}

[DBus (name = "org.gnome.World.Highscore2.Runner")]
public class Highscore.Nintendo64Server : PlatformServer {
    public async uint get_players () throws Error {
        var n64_core = core as Hs.Nintendo64Core;
        return n64_core.get_players ();
    }

    public async void set_controller_present (uint player, bool present) throws Error {
        var n64_core = core as Hs.Nintendo64Core;
        n64_core.set_controller_present (player, present);
    }
}
