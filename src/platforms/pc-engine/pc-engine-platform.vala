// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.PcEngine.Platform : Highscore.Platform {
    construct {
        platform = PC_ENGINE;
        id = "pc-engine";

        var region = RegionUtils.get_current ();
        if (region == ASIA || region == FRANCE) {
            name = _("PC Engine");
            icon_name = "platform-pc-engine-symbolic";
        } else {
            if (region == EUROPE)
                name = _("TurboGrafx");
            else
                name = _("TurboGrafx-16");

            icon_name = "platform-turbografx-16-symbolic";
        }

        mime_types = { "application/x-pc-engine-rom" };
        extensions = { "pce" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.PC_ENGINE;
    }

#if APP
    public override Highscore.ControllerFactory create_controller_factory (Game? game) {
        return new ControllerFactory (game);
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

    public override string? get_effective_controller (Game game) {
        var settings = game.get_settings ().get_platform (PC_ENGINE);

        if (settings.get_boolean ("six-button-controller"))
            return "pc-engine-6button";

        return "pc-engine";
    }
#endif

#if RUNNER
    public override uint register_server (Runner runner, DBusConnection connection, string path) throws Error {
        return connection.register_object<Server> (path, new Server (runner));
    }
#endif
}
