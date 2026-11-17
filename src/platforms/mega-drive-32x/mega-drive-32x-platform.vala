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
        mime_types = { "application/x-genesis-32x-rom" };
        extensions = { "32x", "mdx" };
        filter_platform = VideoFilterPlatform.MEGA_DRIVE_32X;
    }

#if APP
    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }
#endif
}
