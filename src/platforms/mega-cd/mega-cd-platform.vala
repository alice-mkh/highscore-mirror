// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaCd.Platform : MegaDrive.Platform {
    construct {
        platform = MEGA_CD;
        id = "mega-cd";
    }

    public override string get_name () {
        var region = RegionUtils.get_current ();

        if (region == NORTH_AMERICA)
            return _("Sega CD");

        return _("Mega-CD");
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
