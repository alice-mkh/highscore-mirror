// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.NeoGeoPocket.Platform : Highscore.Platform {
    construct {
        platform = NEO_GEO_POCKET;
        id = "neo-geo-pocket";
        name = _("Neo Geo Pocket");
        icon_name = "platform-neo-geo-pocket-symbolic";
        mime_types = { "application/x-neo-geo-pocket-rom" };
        extensions = { "ngp" };
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.NEO_GEO_POCKET;
    }

#if APP
    public override Highscore.ControllerFactory create_controller_factory (Game? game) {
        return new ControllerFactory (game);
    }

    // Empty metadata and parser with a bumped version
    // for the purpose of migrating NGPC games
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
