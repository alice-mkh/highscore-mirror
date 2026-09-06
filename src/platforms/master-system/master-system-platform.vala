// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.MasterSystem.Platform : Highscore.Platform {
    construct {
        platform = MASTER_SYSTEM;
        id = "master-system";

        if (RegionUtils.get_current () == ASIA)
            name = _("Sega Mark III");
        else
            name = _("Master System");

        icon_name = "platform-master-system-symbolic";
        mime_types = { "application/x-sms-rom" };
        extensions = { "sms" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.MASTER_SYSTEM;
    }

#if APP
    public override Highscore.ControllerFactory create_controller_factory (Game? game) {
        return new ControllerFactory (game);
    }

    public override GameMetadata? create_metadata () {
        return new Metadata.empty ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }

    public override PlatformProperties? create_properties (Game game) {
        return new Properties (game);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }

    public override SnapshotPlatformMetadata? create_snapshot_metadata () {
        return new SnapshotMetadata ();
    }

    public override async Object? create_proxy (DBusConnection connection, string path) throws Error {
        return yield connection.get_proxy<Proxy> (null, path);
    }

    public override Highscore.Controller[] get_available_controllers (Game game) {
        var metadata = game.metadata as Metadata;
        var accessory = metadata.get_accessory ();
        string id;

        switch (accessory) {
            case NONE:
                id = "master-system";
                break;
            case LIGHT_PHASER:
                id = "master-system-light-phaser";
                break;
            case PADDLE:
                id = "master-system-paddle";
                break;
            default:
                assert_not_reached ();
        }

        var factory = create_controller_factory (game);

        return { factory.create_controller (id, null, 0) };
    }
#endif

#if RUNNER
    public override uint register_server (Runner runner, DBusConnection connection, string path) throws Error {
        return connection.register_object<Server> (path, new Server (runner));
    }
#endif
}
