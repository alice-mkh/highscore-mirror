// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GameBoy.Platform : Highscore.Platform {
    construct {
        platform = GAME_BOY;
        id = "game-boy";
        name = _("Game Boy");
        icon_name = "platform-game-boy-symbolic";
        mime_types = { "application/x-gameboy-rom" };
        extensions = { "gb", "sgb" };
        filter_platform = VideoFilterPlatform.GAME_BOY;

#if APP
        add_color_correction_preference (new ColorCorrectionPreference (
            GAME_BOY,
            "color-correction-mode",
            _("Game Boy"),
            typeof (ColorCorrectionMode),
            value => ((ColorCorrectionMode) value).get_display_name (),
            ColorCorrectionMode.bind_settings
        ));

        // Copy of the GBA setting for games that can run in GBA mode
        add_color_correction_preference (new ColorCorrectionPreference (
            GAME_BOY_ADVANCE,
            "color-correction-mode",
            _("Game Boy Advance"),
            typeof (GameBoyAdvance.ColorCorrectionMode),
            value => ((GameBoyAdvance.ColorCorrectionMode) value).get_display_name (),
            GameBoyAdvance.ColorCorrectionMode.bind_settings
        ));
#endif
    }

#if APP
    public override Highscore.ControllerFactory create_controller_factory (Game? game) {
        return new ControllerFactory (game);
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

    public override Highscore.Platform get_effective_platform (Game game) {
        return Model.get_effective_platform (game);
    }

    public override Highscore.Platform get_presentation_platform (Game game) {
        return Model.get_presentation_platform (game);
    }

    public override VideoFilterCategory get_effective_filter_categories (Game game) {
        var metadata = game.metadata as Metadata;

        return metadata.get_effective_filter_categories ();
    }

    public override ColorCorrectionPreference[] get_effective_color_correction_preferences (Game game) {
        var metadata = game.metadata as Metadata;
        var models = metadata.get_supported_models ();
        ColorCorrectionPreference[] ret = {};

        if (Hs.GameBoyModel.DMG in models || Hs.GameBoyModel.MGB in models)
            ret += get_color_correction_preference (GAME_BOY, "color-correction-mode");

        if (Hs.GameBoyModel.AGB in models)
            ret += get_color_correction_preference (GAME_BOY_ADVANCE, "color-correction-mode");

        return ret;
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

    public override Highscore.Controller[] get_available_controllers (Game game) {
        var metadata = game.metadata as Metadata;
        var models = metadata.get_supported_models ();
        Highscore.Controller[] ret = {};

        if (Hs.GameBoyModel.DMG in models ||
            Hs.GameBoyModel.MGB in models ||
            Hs.GameBoyModel.CGB in models ||
            Hs.GameBoyModel.AGB in models) {
            var factory = create_controller_factory (game);

            ret += factory.create_controller ("game-boy", null, 0);
        }

        if (Hs.GameBoyModel.SGB in models || Hs.GameBoyModel.SGB2 in models) {
            var registry = PlatformRegistry.get_instance ();
            var sgb_platform = registry.get_platform (SUPER_GAME_BOY);
            var factory = sgb_platform.create_controller_factory (game);

            ret += factory.create_controller ("super-nes", null, 0);
        }

        return ret;
    }

    public override string? get_effective_controller (Game game) {
        var settings = game.get_settings ().get_platform (GAME_BOY);

        if (settings.get_user_value ("model") == null) {
            var metadata = game.metadata as Metadata;
            var model = metadata.get_default_model ();
            settings.set_string ("model", Model.to_string (model));
        }

        var model = (Hs.GameBoyModel) settings.get_enum ("model");
        if (model == Hs.GameBoyModel.SGB || model == Hs.GameBoyModel.SGB2) {
            return "super-nes";
        }

        return "game-boy";
    }
#endif

#if RUNNER
    public override uint register_server (Runner runner, DBusConnection connection, string path) throws Error {
        return connection.register_object<Server> (path, new Server (runner));
    }
#endif
}
