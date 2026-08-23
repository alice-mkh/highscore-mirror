// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Atari7800.Platform : Highscore.Platform {
    construct {
        platform = ATARI_7800;
        id = "atari-7800";
        name = _("Atari 7800");
        icon_name = "platform-atari-7800-symbolic";
        mime_types = { "application/x-atari-7800-rom" };
        extensions = { "a78" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.ATARI_7800;
    }

#if APP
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

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }

    public override SnapshotPlatformMetadata? create_snapshot_metadata () {
        return new SnapshotMetadata ();
    }

    public override async Object? create_proxy (DBusConnection connection, string path) throws Error {
        return yield connection.get_proxy<Proxy> (null, path);
    }

    public override PlatformController[] get_available_controllers (Game game) {
        var metadata = game.metadata as Metadata;

        bool has_joystick = false;
        bool has_lightgun = false;

        foreach (var controller in metadata.get_controllers ()) {
            switch (controller) {
                case NONE:
                    break;
                case JOYSTICK:
                    has_joystick = true;
                    break;
                case LIGHTGUN:
                    has_lightgun = true;
                    break;
                default:
                    assert_not_reached ();
            }
        }

        var controller_set = create_controller_set (game);
        PlatformController[] ret = {};

        if (has_joystick)
            ret += controller_set.get_controller ("atari-7800");
        if (has_lightgun)
            ret += controller_set.get_controller ("atari-7800-lightgun");

        return ret;
    }
#endif

#if RUNNER
    public override uint register_server (Runner runner, DBusConnection connection, string path) throws Error {
        return connection.register_object<Server> (path, new Server (runner));
    }
#endif
}
