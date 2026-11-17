// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaCd32X.Platform : MegaCd.Platform {
    construct {
        platform = MEGA_CD_32X;
        id = "mega-cd-32x";

        // See https://segaretro.org/Sega_Mega-CD_32X
        var region = RegionUtils.get_current ();
        if (region == ASIA)
            name = _("Super 32X CD");
        else if (region == NORTH_AMERICA)
            name = _("Sega CD 32X");
        else
            name = _("Mega-CD 32X");

        icon_name = "platform-mega-cd-32x-symbolic";
    }

#if APP
    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }
#endif
}
