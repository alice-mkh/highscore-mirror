// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaCd32X.Platform : MegaCd.Platform {
    construct {
        platform = MEGA_CD_32X;
        id = "mega-cd-32x";
    }

    public override string get_name () {
        // See https://segaretro.org/Sega_Mega-CD_32X

        var region = RegionUtils.get_current ();

        if (region == ASIA)
            return _("Super 32X CD");

        if (region == NORTH_AMERICA)
            return _("Sega CD 32X");

        return _("Mega-CD 32X");
    }
}
