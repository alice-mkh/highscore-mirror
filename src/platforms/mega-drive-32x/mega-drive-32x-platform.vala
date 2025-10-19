// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive32X.Platform : MegaDrive.Platform {
    construct {
        platform = MEGA_DRIVE_32X;
        id = "mega-drive-32x";
        /* translators: known as "Mega Drive 32X", "Mega 32X" or "Super 32X" in other places */
        name = _("Sega 32X");
        icon_name = "platform-mega-drive-32x-symbolic";
        filter_platform = VideoFilterPlatform.MEGA_DRIVE_32X;
    }

    public override string[] get_mime_types () {
        return { "application/x-genesis-32x-rom" };
    }

    public override string[] get_extensions () {
        return { "32x", "mdx" };
    }
}
