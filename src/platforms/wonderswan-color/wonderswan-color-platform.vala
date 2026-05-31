// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WonderSwanColor.Platform : WonderSwan.Platform {
    construct {
        platform = WONDERSWAN_COLOR;
        id = "wonderswan-color";
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.WONDERSWAN_COLOR;
    }

    public override string get_name (Region region) {
        return _("WonderSwan Color");
    }

    public override string[] get_mime_types () {
        return { "application/x-wonderswan-color-rom", };
    }

    public override string[] get_extensions () {
        return { "wsc" };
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
