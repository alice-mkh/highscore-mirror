// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WonderSwanColor.Platform : WonderSwan.Platform {
    construct {
        platform = WONDERSWAN_COLOR;
        id = "wonderswan-color";
        name = _("WonderSwan Color");
        icon_name = "platform-wonderswan-color-symbolic";
        mime_types = { "application/x-wonderswan-color-rom" };
        extensions = { "wsc" };
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.WONDERSWAN_COLOR;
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
