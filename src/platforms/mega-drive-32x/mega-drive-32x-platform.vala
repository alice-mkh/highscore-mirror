// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive32X.Platform : MegaDrive.Platform {
    construct {
        platform = MEGA_DRIVE_32X;
        id = "mega-drive-32x";
        filter_platform = VideoFilterPlatform.MEGA_DRIVE_32X;
    }

    public override string get_name () {
        // See https://segaretro.org/Sega_32X

        var region = RegionUtils.get_current ();

        if (region == ASIA)
            return _("Super 32X");

        if (region == NORTH_AMERICA)
            return _("Sega Genesis 32X");

        if (region == BRAZIL)
            return _("Mega 32X");

        return _("Mega Drive 32X");
    }

    public override string[] get_mime_types () {
        return { "application/x-genesis-32x-rom" };
    }

    public override string[] get_extensions () {
        return { "32x", "mdx" };
    }
}
