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
