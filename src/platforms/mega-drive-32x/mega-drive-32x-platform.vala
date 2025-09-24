// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive32X.Platform : MegaDrive.Platform {
    public Platform (Highscore.Platform md_platform) {
        Object (parent: md_platform);
    }

    construct {
        platform = MEGA_DRIVE_32X;
        id = "mega-drive-32x";
        /* translators: known as "Mega Drive 32X", "Mega 32X" or "Super 32X" in other places */
        name = _("Sega 32X");
        icon_name = "platform-mega-drive-symbolic";

        set_mime_types ({ "application/x-genesis-32x-rom" });
        set_extensions ({ "32x", "mdx" });
    }
}
