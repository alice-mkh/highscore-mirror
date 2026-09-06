// This file is part of Highscore. License: GPL-3.0-or-later

// Keep in sync with SNES delegate
internal class Highscore.SuperGameBoy.RunnerDelegate : GameBoy.RunnerDelegate {
    private uint n_players;

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    public override async void after_load () throws Error {
        yield base.after_load ();

        var snes_proxy = runner.get_platform_proxy (SUPER_NES) as SuperNes.Proxy;
        var metadata = runner.game.metadata as GameBoy.Metadata;

        // This is a separate database from the SNES one
        n_players = Databases.get_multitap_players (metadata.title);

        if (n_players > Hs.SUPER_NES_DEFAULT_PLAYERS)
            yield snes_proxy.set_accessory (MULTITAP);
        else
            yield snes_proxy.set_accessory (NONE);
    }

    public override uint get_n_players () {
        return n_players;
    }
}
