// This file is part of Highscore. License: GPL-3.0+.

[DBus (name = "org.gnome.World.Highscore2.Runner")]
public class Highscore.MasterSystem.Server : PlatformServer {
    public async void press_pause () throws Error {
        runner.schedule_adjust_input_state (state => {
            state->master_system.pause_button = true;
        });
    }
}
