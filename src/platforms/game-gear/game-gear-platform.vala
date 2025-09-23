// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameGear.Platform : Highscore.Platform {
    construct {
        platform = GAME_GEAR;
        id = "game-gear";
        name = _("Game Gear");
        icon_name = "platform-game-gear-symbolic";

        set_mime_types ({ "application/x-gamegear-rom" });
        set_extensions ({ "gg" });

        filter_categories = HANDHELD;

        controls_type = typeof (Controls);
        metadata_type = typeof (Metadata);
        parser_type = typeof (Parser);
        screen_set_type = typeof (ScreenSet);
    }
}
