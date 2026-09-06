// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.NintendoDs.Platform : Highscore.Platform {
    construct {
        platform = NINTENDO_DS;
        id = "nintendo-ds";
        name = _("Nintendo DS");
        icon_name = "platform-nintendo-ds-symbolic";
        mime_types = { "application/vnd.nintendo.nitro.rom", "application/x-nintendo-ds-rom" };
        extensions = { "nds" };
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.NINTENDO_DS;

#if APP
        add_color_correction_preference (new ColorCorrectionPreference (
            NINTENDO_DS,
            "color-correction-mode",
            _("Nintendo DS"),
            typeof (ColorCorrectionMode),
            value => ((ColorCorrectionMode) value).get_display_name (),
            ColorCorrectionMode.bind_settings
        ));
#endif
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

    public override Highscore.ScreenSet? create_screen_set (
        Highscore.ScreenSet.Mode mode,
        Game game,
        Runner? runner,
        Snapshot? snapshot
    ) requires (runner != null || snapshot != null) {
        return new ScreenSet (mode, game, runner, snapshot);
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
