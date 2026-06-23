// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NeoGeoPocketColor.Platform : NeoGeoPocket.Platform {
    construct {
        platform = NEO_GEO_POCKET_COLOR;
        id = "neo-geo-pocket-color";
        name = _("Neo Geo Pocket Color");
        icon_name = "platform-neo-geo-pocket-color-symbolic";
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.NEO_GEO_POCKET_COLOR;
    }

    public override string[] get_mime_types () {
        return { "application/x-neo-geo-pocket-color-rom" };
    }

    public override string[] get_extensions () {
        return { "ngc" };
    }

#if UI_PROCESS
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
