// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Sg1000.RunnerDelegate : Highscore.RunnerDelegate {
    private uint n_players;

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    public override async void after_load () throws Error {
        var proxy = runner.get_platform_proxy (SG1000) as Proxy;

        n_players = yield proxy.get_players ();

        for (int i = 1; i < n_players; i++)
            runner.set_control_enabled (i, "pause", false);
    }

    public override uint get_n_players () {
        return n_players;
    }
}
