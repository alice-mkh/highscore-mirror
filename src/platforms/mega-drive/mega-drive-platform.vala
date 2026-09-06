// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.MegaDrive.Platform : Highscore.Platform {
    construct {
        platform = MEGA_DRIVE;
        id = "mega-drive";

        if (RegionUtils.get_current () == NORTH_AMERICA)
            name = _("Sega Genesis");
        else
            name = _("Mega Drive");

        icon_name = "platform-mega-drive-symbolic";
        mime_types = { "application/x-genesis-rom" };
        extensions = { "gen", "smd", "sgd" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.MEGA_DRIVE;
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

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }

    public override async Object? create_proxy (DBusConnection connection, string path) throws Error {
        return yield connection.get_proxy<Proxy> (null, path);
    }

    public override Highscore.Controller[] get_available_controllers (Game game) {
        var metadata = game.metadata as Metadata;
        var id = metadata.supports_6_button_pad () ? "mega-drive-6button" : "mega-drive";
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
