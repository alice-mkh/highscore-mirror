// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PcEngineCd.Platform : PcEngine.Platform {
    construct {
        platform = PC_ENGINE_CD;
        id = "pc-engine-cd";

        var region = RegionUtils.get_current ();
        if (region == ASIA || region == FRANCE) {
            name = _("PC Engine CD-ROM²");
            icon_name = "platform-pc-engine-cd-symbolic";
        } else {
            name = _("TurboGrafx-CD");
            icon_name = "platform-turbografx-cd-symbolic";
        }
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
