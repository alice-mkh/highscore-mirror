// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Nes.RunnerDelegate : Highscore.RunnerDelegate {
    private uint n_players;

    public Hs.NesMicLevel mic_level { get; set; default = QUIET; }

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    construct {
        notify["mic-level"].connect (() => {
            runner.input_buffer.modify_input_state (state => {
                state->nes.mic_level = mic_level;
            });
        });
    }

    public override async void after_load () throws Error {
        var proxy = runner.get_platform_proxy (NES) as Proxy;

        n_players = yield proxy.get_players ();

        var accessory = yield proxy.get_accessory ();
        switch (accessory) {
            case ZAPPER:
                runner.set_controller_type (0, "nes-zapper");
                break;
            case PADDLE:
                runner.set_controller_type (0, "nes-paddle");
                break;
            default:
            case NONE:
                break;
        }

        bool has_mic = yield proxy.get_has_mic ();

        for (int i = 0; i < Hs.NES_MAX_PLAYERS; i++)
            runner.set_control_enabled (i, "toggle-mic", has_mic && i == 1);
    }

    public override async void after_reset (bool hard) throws Error {
        mic_level = QUIET;
    }

    public override async void after_load_state (SnapshotPlatformMetadata? metadata) throws Error {
        mic_level = QUIET;
    }

    public override uint get_n_players () {
        return n_players;
    }
}
