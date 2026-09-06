// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER
internal class Highscore.Atari7800.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async void set_controller (uint port, Hs.Atari7800Controller controller) throws Error {
        var atari_core = core as Hs.Atari7800Core;
        atari_core.set_controller (port, controller);
    }

    public async Hs.Atari7800Difficulty get_default_difficulty (uint player) throws Error {
        var atari_core = core as Hs.Atari7800Core;
        return atari_core.get_default_difficulty (player);
    }

    public async void press_pause () throws Error {
        runner.schedule_adjust_input_state (state => {
            state->atari_7800.pause_button = true;
        });
    }

    public async void press_select () throws Error {
        runner.schedule_adjust_input_state (state => {
            state->atari_7800.select_button = true;
        });
    }
}
#else
internal interface Highscore.Atari7800.Proxy : Object {
    public abstract async void set_controller (uint port, Hs.Atari7800Controller controller) throws Error;
    public abstract async Hs.Atari7800Difficulty get_default_difficulty (uint player) throws Error;
    public abstract async void press_pause () throws Error;
    public abstract async void press_select () throws Error;
}
#endif
