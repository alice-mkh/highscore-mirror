// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaCd.Platform : MegaDrive.Platform {
    public Platform (Highscore.Platform md_platform) {
        Object (parent: md_platform);
    }

    construct {
        platform = MEGA_CD;
        id = "mega-cd";
        /* translators: known as "Mega-CD" in most of the world */
        name = _("Sega CD");
        icon_name = "platform-mega-cd-symbolic";

        set_mime_types ({ "application/x-cue" });
        set_extensions ({ "bin+cue" });
    }

    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }

    public override Highscore.Platform get_effective_platform (Game game) {
        return MegaDrive.Metadata.get_effective_cd_platform (game);
    }
}
