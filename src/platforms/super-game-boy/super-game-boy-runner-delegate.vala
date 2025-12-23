// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SuperGameBoy.RunnerDelegate : GameBoy.RunnerDelegate {
    private SuperNes.RunnerDelegate snes_delegate;

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    construct {
        snes_delegate = new SuperNes.RunnerDelegate (runner);
    }

    public override async void before_load () throws Error {
        yield base.before_load ();
        yield snes_delegate.before_load ();
    }

    public override uint get_n_players () {
        return snes_delegate.get_n_players ();
    }
}
