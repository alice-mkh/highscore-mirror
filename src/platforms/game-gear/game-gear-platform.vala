// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GameGear.Platform : Highscore.Platform {
    construct {
        platform = GAME_GEAR;
        id = "game-gear";
        name = _("Game Gear");
        icon_name = "platform-game-gear-symbolic";
        mime_types = { "application/x-gamegear-rom" };
        extensions = { "gg" };
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.GAME_GEAR;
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

    public override Highscore.ScreenSet? create_screen_set (
        Highscore.ScreenSet.Mode mode,
        Game game,
        Runner? runner,
        Snapshot? snapshot
    ) requires (runner != null || snapshot != null) {
        return new ScreenSet (mode, game, runner, snapshot);
    }
#endif
}
