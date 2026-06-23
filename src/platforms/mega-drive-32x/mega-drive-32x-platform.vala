// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive32X.Platform : MegaDrive.Platform {
    construct {
        platform = MEGA_DRIVE_32X;
        id = "mega-drive-32x";

        // See https://segaretro.org/Sega_32X-CD_32X
        var region = RegionUtils.get_current ();
        if (region == ASIA)
            name = _("Super 32X");
        else if (region == NORTH_AMERICA)
            name = _("Sega Genesis 32X");
        else if (region == BRAZIL)
            name = _("Mega 32X");
        else
            name = _("Mega Drive 32X");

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
