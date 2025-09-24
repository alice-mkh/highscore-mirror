// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaCd.Platform : MegaDrive.Platform {
    construct {
        platform = MEGA_CD;
        id = "mega-cd";
        /* translators: known as "Mega-CD" in most of the world */
        name = _("Sega CD");
        icon_name = "platform-mega-cd-symbolic";
    }

    public override string[] get_mime_types () {
        return { "application/x-cue" };
    }

    public override string[] get_extensions () {
        return { "bin+cue" };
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
