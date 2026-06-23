// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlayStation.Platform : Highscore.Platform {
    construct {
        platform = PLAYSTATION;
        id = "playstation";
        name = _("PlayStation");
        icon_name = "platform-playstation-symbolic";
        mime_types = { "application/x-cue", "application/x-mame-chd" };
        extensions = { "bin+cue", "bin+cue+sbi", "chd" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.PLAYSTATION;
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game) {
        return new ControllerSet (game);
    }

    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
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

    public override async Object? create_proxy (DBusConnection connection, string path) throws Error {
        return yield connection.get_proxy<Proxy> (null, path);
    }
#endif

#if RUNNER_PROCESS
    public override uint register_server (Runner runner, DBusConnection connection, string path) throws Error {
        return connection.register_object<Server> (path, new Server (runner));
    }
#endif
}
