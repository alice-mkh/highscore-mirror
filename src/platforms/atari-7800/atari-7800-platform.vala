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

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game) {
        return new ControllerSet (game);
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
#endif

#if RUNNER_PROCESS
    public override uint register_server (Runner runner, DBusConnection connection, string path) throws Error {
        return connection.register_object<Server> (path, new Server (runner));
    }
#endif
}
