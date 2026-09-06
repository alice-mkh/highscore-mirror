// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.WonderSwan.Platform : Highscore.Platform {
    construct {
        platform = WONDERSWAN;
        id = "wonderswan";
        name = _("WonderSwan");
        icon_name = "platform-wonderswan-symbolic";
        mime_types = { "application/x-wonderswan-rom" };
        extensions = { "ws" };
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.WONDERSWAN;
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

    public override string? get_effective_controller (Game game) {
        var settings = game.get_settings ().get_platform (WONDERSWAN);

        if (settings.get_user_value ("rotated") == null) {
            var metadata = game.metadata as Metadata;
            settings.set_boolean ("rotated", metadata.vertical);
        }

        bool rotated = settings.get_boolean ("rotated");

        return rotated ? "wonderswan-portrait" : "wonderswan-landscape";
    }
#endif
}
