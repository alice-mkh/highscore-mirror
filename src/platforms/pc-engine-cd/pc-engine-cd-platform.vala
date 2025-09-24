// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PcEngineCd.Platform : PcEngine.Platform {
    public Platform (Highscore.Platform pce_platform) {
        Object (parent: pce_platform);
    }

    construct {
        platform = PC_ENGINE_CD;
        id = "pc-engine-cd";
        /* translators: known as "CD-ROM²" in eastern Asia and France */
        name = _("TurboGrafx-CD");
        icon_name = "platform-pc-engine-cd-symbolic";

        set_mime_types ({ "application/x-cue" });
        set_extensions ({ "bin+cue" });
    }

    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }
}
