// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.Sg1000.Platform : Highscore.Platform {
    construct {
        platform = SG1000;
        id = "sg-1000";
        name = _("SG-1000");
        icon_name = "platform-sg-1000-symbolic";
        mime_types = { "application/x-sg1000-rom" };
        extensions = { "sg" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.SG1000;
    }

#if APP
    public override Highscore.ControllerFactory create_controller_factory (Game? game) {
        return new ControllerFactory (game);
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
