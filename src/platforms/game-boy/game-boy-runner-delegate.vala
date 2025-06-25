// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoy.RunnerDelegate : Highscore.RunnerDelegate {
    public Hs.GameBoyModel model { get; private set; }

    private Settings settings;
    private uint n_players;

    construct {
        settings = new GameSettings (runner.game).get_platform ();

        if (settings.get_user_value ("model") == null) {
            var metadata = runner.game.metadata as Metadata;
            var model = metadata.get_default_model ();
            settings.set_string ("model", Model.to_string (model));
        }

        runner.set_rumble_enabled (0, true);

        n_players = 1;
    }

    public override async void before_load () throws Error {
        if (!runner.load_on_startup)
            yield reset_model ();
    }

    public override async void after_load () throws Error {
        if (runner.platform.platform == SUPER_GAME_BOY) {
            var snes_proxy = runner.get_platform_proxy (SUPER_NES) as SuperNes.Proxy;
            n_players = yield snes_proxy.get_players ();
        }
    }

    public override async void before_reset (bool hard) throws Error {
        yield reset_model ();
    }

    public override async void before_load_state (SnapshotPlatformMetadata? metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        model = platform_metadata.model;

        var proxy = runner.get_platform_proxy (GAME_BOY) as Proxy;
        yield proxy.set_model (model);
    }

    public override async void save_state (SnapshotPlatformMetadata metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        platform_metadata.model = model;
    }

    private async void reset_model () throws Error {
        var proxy = runner.get_platform_proxy (GAME_BOY) as Proxy;

        var settings = new GameSettings (runner.game).get_platform ();
        bool model_set = settings.get_user_value ("model") != null;

        if (model_set) {
            var model_str = settings.get_string ("model");
            model = Model.from_string (model_str);
        } else {
            var metadata = runner.game.metadata as Metadata;
            model = metadata.get_default_model ();
        }

        yield proxy.set_model (model);
    }

    public override uint get_n_players () {
        return n_players;
    }
}
