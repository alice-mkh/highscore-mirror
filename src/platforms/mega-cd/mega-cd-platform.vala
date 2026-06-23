// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaCd.Platform : MegaDrive.Platform {
    construct {
        platform = MEGA_CD;
        id = "mega-cd";

        if (RegionUtils.get_current () == NORTH_AMERICA)
            name = _("Sega CD");
        else
            name = _("Mega-CD");

        icon_name = "platform-mega-cd-symbolic";
    }

    public override string[] get_mime_types () {
        return { "application/x-cue", "application/x-mame-chd" };
    }

    public override string[] get_extensions () {
        return { "bin+cue", "chd" };
    }

#if UI_PROCESS
    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }
#endif
}
