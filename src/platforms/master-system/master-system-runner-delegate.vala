// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MasterSystem.RunnerDelegate : Highscore.RunnerDelegate {
    private bool enable_fm_audio;
    private uint n_players;

    private Databases.FMAudioSupport fm_audio_support;

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    public override async void before_load () throws Error {
        var metadata = runner.game.metadata as Metadata;

        fm_audio_support = metadata.get_fm_audio_support ();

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
                runner.set_controller (0, "master-system-light-phaser");
                break;
            case PADDLE:
                runner.set_controller (0, "master-system-paddle");
                break;
            default:
                assert_not_reached ();
        }

        yield proxy.set_accessory (accessory);
    }

    public override async void before_reset (bool hard) throws Error {
        if (hard)
            yield reset_fm_audio ();
    }

    private bool get_effective_fm_audio (bool fm_audio) {
        switch (fm_audio_support) {
            case REQUIRED:
                return true;
            case UNSUPPORTED:
                return false;
            case OPTIONAL:
            case UNKNOWN:
                return fm_audio;
            default:
                assert_not_reached ();
        }
    }

    private async void reset_fm_audio () throws Error {
        var settings = runner.game.get_settings ().get_platform (MASTER_SYSTEM);

        enable_fm_audio = get_effective_fm_audio (settings.get_boolean ("fm-audio"));

        var proxy = runner.get_platform_proxy (MASTER_SYSTEM) as Proxy;
        yield proxy.set_enable_fm_audio (enable_fm_audio);
    }

    public override async void before_load_state (SnapshotPlatformMetadata? metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        enable_fm_audio = get_effective_fm_audio (platform_metadata.enable_fm_audio);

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
