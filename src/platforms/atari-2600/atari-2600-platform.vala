// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.Atari2600.Platform : Highscore.Platform {
    construct {
        platform = ATARI_2600;
        id = "atari-2600";
        name = _("Atari 2600");
        icon_name = "platform-atari-2600-symbolic";
        mime_types = { "application/x-atari-2600-rom" };
        extensions = { "a26" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.ATARI_2600;
    }

#if APP
    public override Highscore.ControllerFactory create_controller_factory (Game? game) {
        return new ControllerFactory (game);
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

#if RUNNER
    public override uint register_server (Runner runner, DBusConnection connection, string path) throws Error {
        return connection.register_object<Server> (path, new Server (runner));
    }
#endif
}
