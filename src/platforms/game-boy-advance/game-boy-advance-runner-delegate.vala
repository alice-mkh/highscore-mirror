// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GameBoyAdvance.RunnerDelegate : Highscore.RunnerDelegate {
    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    construct {
        runner.set_rumble_enabled (0, true);
    }
}
