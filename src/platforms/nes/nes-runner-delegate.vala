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

        var metadata = runner.game.metadata as Metadata;
        var system = metadata.system;

        if (NES_NTSC in system)
            system = NES_NTSC;
        else if (FAMICOM in system)
            system = FAMICOM;
        else if (NES_PAL in system)
            system = NES_PAL;
        else if (DENDY in system)
            system = DENDY;

        switch (metadata.accessory) {
            case ZAPPER:
                runner.set_controller_type (0, "nes-zapper");
                break;
            case ARKANOID:
                runner.set_controller_type (0, "nes-paddle");
                break;
            case FOUR_PLAYERS:
                break;
            default:
                break;
        }

        bool has_mic = (system == FAMICOM);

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
