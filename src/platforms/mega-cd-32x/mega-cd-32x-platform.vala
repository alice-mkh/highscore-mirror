// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaCd32X.Platform : MegaCd.Platform {
    public Platform (MegaCd.Platform parent) {
        Object (parent: parent);
    }

    construct {
        platform = MEGA_CD_32X;
        id = "mega-cd-32x";
        /* translators: known as "Mega-CD 32X" or "Super 32X CD" in other places */
        name = _("Sega CD 32X");
        icon_name = "platform-mega-cd-32x-symbolic";

        set_get_effective_platform_func (
            MegaDrive.Metadata.get_effective_cd_platform
        );
    }
}
