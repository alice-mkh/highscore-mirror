// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NeoGeoPocket.Platform : Highscore.Platform {
    construct {
        platform = NEO_GEO_POCKET;
        id = "neo-geo-pocket";
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.NEO_GEO_POCKET;
    }

    public override string get_name (Region region) {
        return _("Neo Geo Pocket");
    }

    public override string[] get_mime_types () {
        return { "application/x-neo-geo-pocket-rom" };
    }

    public override string[] get_extensions () {
        return { "ngp" };
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game, Region region) {
        return new ControllerSet (game, region);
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
