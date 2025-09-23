// This file is part of Highscore. License: GPL-3.0-or-later

// Copy of SNES delegate but inherits from GB one - keep these in sync
public class Highscore.SuperGameBoy.RunnerDelegate : GameBoy.RunnerDelegate {
    private uint n_players;

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    public override async void after_load () throws Error {
        var proxy = runner.get_platform_proxy (SUPER_NES) as SuperNes.Proxy;

        n_players = yield proxy.get_players ();
    }

    public override uint get_n_players () {
        return n_players;
    }
}
