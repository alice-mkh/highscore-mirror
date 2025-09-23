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

        screen_set_type = typeof (ScreenSet);
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }

    public override GameMetadata? create_metadata () {
        return new Metadata.empty ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }
}
