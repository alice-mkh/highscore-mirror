// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.SuperNes.Platform : Highscore.Platform {
    construct {
        platform = SUPER_NES;
        id = "snes";

        if (RegionUtils.get_current () == ASIA) {
            name = _("Super Famicom");
        } else {
            /* translators: "Super Nintendo (SNES)" is used instead of
               "Super Nintendo Entertainment System" because the full name
               doesn't fit into the sidebar */
            name = _("Super Nintendo (SNES)");
        }

        icon_name = "platform-snes-symbolic";
        mime_types = { "application/vnd.nintendo.snes.rom" };
        extensions = { "sfc", "smc" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.SUPER_NES;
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
#endif

#if RUNNER
    public override uint register_server (Runner runner, DBusConnection connection, string path) throws Error {
        return connection.register_object<Server> (path, new Server (runner));
    }
#endif
}
