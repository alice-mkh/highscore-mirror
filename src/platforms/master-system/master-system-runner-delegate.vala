// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MasterSystem.RunnerDelegate : Highscore.RunnerDelegate {
    private bool enable_fm_audio;
    private uint n_players;

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    public override async void before_load () throws Error {
        yield reset_fm_audio ();
    }

    public override async void after_load () throws Error {
        var proxy = runner.get_platform_proxy (MASTER_SYSTEM) as Proxy;

        n_players = yield proxy.get_players ();

        var metadata = runner.game.metadata as Metadata;
        var accessory = metadata.get_accessory ();

        switch (accessory) {
            case NONE:
                break;
            case LIGHT_PHASER:
                runner.set_controller_type (0, "master-system-light-phaser");
                break;
            case PADDLE:
                runner.set_controller_type (0, "master-system-paddle");
                break;
            default:
                assert_not_reached ();
        }

        yield proxy.set_accessory (accessory);

        for (int i = 1; i < n_players; i++)
            runner.set_control_enabled (i, "pause", false);
    }

    public override async void before_reset (bool hard) throws Error {
        if (hard)
            yield reset_fm_audio ();
    }

    private async void reset_fm_audio () throws Error {
        var settings = new GameSettings (runner.game).get_platform (MASTER_SYSTEM);

        enable_fm_audio = settings.get_boolean ("fm-audio");

        var proxy = runner.get_platform_proxy (MASTER_SYSTEM) as Proxy;
        yield proxy.set_enable_fm_audio (enable_fm_audio);
    }

    public override async void before_load_state (SnapshotPlatformMetadata? metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        enable_fm_audio = platform_metadata.enable_fm_audio;

        var proxy = runner.get_platform_proxy (MASTER_SYSTEM) as Proxy;
        yield proxy.set_enable_fm_audio (enable_fm_audio);
    }

    public override async void save_state (SnapshotPlatformMetadata metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        platform_metadata.enable_fm_audio = enable_fm_audio;
    }

    public override uint get_n_players () {
        return n_players;
    }
}
