// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
public class Highscore.Sg1000.Server : PlatformServer {
    public async uint get_players () throws Error {
        var sms_core = core as Hs.MasterSystemCore;
        return sms_core.get_players ();
    }

    public async void press_pause () throws Error {
        runner.schedule_adjust_input_state (state => {
            state->sg1000.pause_button = true;
        });
    }
}
