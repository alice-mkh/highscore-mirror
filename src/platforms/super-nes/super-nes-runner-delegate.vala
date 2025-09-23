// This file is part of Highscore. License: GPL-3.0-or-later

// Keep this in sync with SGB delegate
public class Highscore.SuperNes.RunnerDelegate : Highscore.RunnerDelegate {
    private uint n_players;

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    public override async void after_load () throws Error {
        var proxy = runner.get_platform_proxy (SUPER_NES) as Proxy;

        n_players = yield proxy.get_players ();
    }

    public override uint get_n_players () {
        return n_players;
    }
}
