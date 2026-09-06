// This file is part of Highscore. License: GPL-3.0-or-later

// Keep this in sync with SGB delegate
internal class Highscore.SuperNes.RunnerDelegate : Highscore.RunnerDelegate {
    private uint n_players;

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    public override async void after_load () throws Error {
        var proxy = runner.get_platform_proxy (SUPER_NES) as Proxy;
        var metadata = runner.game.metadata as Metadata;

        n_players = Databases.get_multitap_players (metadata.title);

        if (n_players > Hs.SUPER_NES_DEFAULT_PLAYERS)
            yield proxy.set_accessory (MULTITAP);
        else
            yield proxy.set_accessory (NONE);
    }

    public override uint get_n_players () {
        return n_players;
    }
}
