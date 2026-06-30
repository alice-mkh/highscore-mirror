// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PcEngine.RunnerDelegate : Highscore.RunnerDelegate {
    public bool six_button_controller { get; set; }
    public bool use_sgx { get; set; }

    private uint n_players;
    private Settings settings;
    private bool is_sgx;

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    construct {
        settings = new GameSettings (runner.game).get_platform (PC_ENGINE);

        settings.bind ("six-button-controller", this, "six-button-controller", GET);

        notify["six-button-controller"].connect (update_pad_mode);

        var sgx_support = Databases.get_supergrafx_support (runner.game);

        switch (sgx_support) {
            case REQUIRED:
                use_sgx = true;
                break;
            case OPTIONAL:
                settings.bind ("use-sgx", this, "use-sgx", GET);
                break;
            case NONE:
                use_sgx = false;
                break;
            default:
                assert_not_reached ();
        }
    }

    private void update_pad_mode () {
        Hs.PcEnginePadMode pad_mode = TWO_BUTTONS;

        if (six_button_controller)
            pad_mode = SIX_BUTTONS;

        for (int i = 0; i < Hs.PC_ENGINE_MAX_PLAYERS; i++) {
            runner.set_controller_type (
                i, six_button_controller ? "pc-engine-6button" : "pc-engine"
            );
        }

        runner.input_buffer.modify_input_state (state => {
            for (int i = 0; i < Hs.PC_ENGINE_MAX_PLAYERS; i++)
                state->pc_engine.pad_mode[i] = pad_mode;
        });
    }

    public override async void before_load () throws Error {
        yield reset_supergrafx ();
    }

    public override async void after_load () throws Error {
        var proxy = runner.get_platform_proxy (PC_ENGINE) as Proxy;

        n_players = yield proxy.get_players ();

        update_pad_mode ();
    }

    public override async void before_reset (bool hard) throws Error {
        if (hard)
            yield reset_supergrafx ();
    }

    private async void reset_supergrafx () throws Error {
        is_sgx = use_sgx;

        var proxy = runner.get_platform_proxy (PC_ENGINE) as Proxy;
        yield proxy.set_enable_supergrafx (is_sgx);
    }

    public override async void before_load_state (SnapshotPlatformMetadata? metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        if (platform_metadata.is_sgx >= 0) {
            is_sgx = platform_metadata.is_sgx == 1;

            var proxy = runner.get_platform_proxy (PC_ENGINE) as Proxy;
            yield proxy.set_enable_supergrafx (is_sgx);
        } else {
            yield reset_supergrafx ();
        }
    }

    public override async void save_state (SnapshotPlatformMetadata metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        platform_metadata.is_sgx = is_sgx ? 1 : 0;
    }

    public override uint get_n_players () {
        return n_players;
    }
}
