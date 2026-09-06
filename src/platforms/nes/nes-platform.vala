// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.Nes.Platform : Highscore.Platform {
    construct {
        platform = NES;
        id = "nes";

        if (RegionUtils.get_current () == ASIA) {
            name = _("Famicom");
            icon_name = "platform-famicom-symbolic";
        } else {
            /* translators: "Nintendo (NES)" is used instead of
               "Nintendo Entertainment System" because the
               full name doesn't fit into the sidebar */
            name = _("Nintendo (NES)");
            icon_name = "platform-nes-symbolic";
        }

        mime_types = { "application/x-nes-rom" };
        extensions = { "nes", "nez" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.NES;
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
        string id;

        switch (metadata.accessory) {
            case ZAPPER:
                id = "nes-zapper";
                break;
            case ARKANOID:
                id = "nes-paddle";
                break;
            default:
                id = "nes";
                break;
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
