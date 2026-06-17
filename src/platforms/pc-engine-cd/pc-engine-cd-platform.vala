// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PcEngineCd.Platform : PcEngine.Platform {
    construct {
        platform = PC_ENGINE_CD;
        id = "pc-engine-cd";
    }

    public override string get_name () {
        var region = RegionUtils.get_current ();

        if (region == ASIA || region == FRANCE)
            return _("PC Engine CD-ROM²");

        return _("TurboGrafx-CD");
    }

    public override string get_icon_name () {
        var region = RegionUtils.get_current ();

        if (region == ASIA || region == FRANCE)
            return "platform-pc-engine-cd-symbolic";

        return "platform-turbografx-cd-symbolic";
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
