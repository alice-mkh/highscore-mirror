// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.Nintendo64.Platform : Highscore.Platform {
    construct {
        platform = NINTENDO_64;
        id = "nintendo-64";
        name = _("Nintendo 64");
        icon_name = "platform-nintendo-64-symbolic";
        mime_types = { "application/x-n64-rom" };
        extensions = { "n64", "z64", "v64" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.NINTENDO_64;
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

    public override PlatformPerformanceGroup? create_performance_group () {
        return new PerformanceGroup (this);
    }

    public override PlatformProperties? create_properties (Game game) {
        return new Properties (game);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }

    public override async Object? create_proxy (DBusConnection connection, string path) throws Error {
        return yield connection.get_proxy<Proxy> (null, path);
    }
#endif

#if RUNNER
    public override uint register_server (Runner runner, DBusConnection connection, string path) throws Error {
        return connection.register_object<Server> (path, new Server (runner));
    }
#endif
}
