// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NeoGeoPocket.Platform : Highscore.Platform {
    construct {
        platform = NEO_GEO_POCKET;
        id = "neo-geo-pocket";
        name = _("Neo Geo Pocket");
        icon_name = "platform-neo-geo-pocket-symbolic";

        set_mime_types ({
            "application/x-neo-geo-pocket-rom",
            "application/x-neo-geo-pocket-color-rom"
        });
        set_extensions ({ "ngp", "ngc" });

        filter_categories = HANDHELD;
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

    public override Highscore.ScreenSet? create_screen_set (
        Highscore.ScreenSet.Mode mode,
        Game game,
        Runner? runner,
        Snapshot? snapshot
    ) requires (runner != null || snapshot != null) {
        return new ScreenSet (mode, game, runner, snapshot);
    }
}
