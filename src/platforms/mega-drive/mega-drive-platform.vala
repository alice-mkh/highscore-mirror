// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive.Platform : Highscore.Platform {
    construct {
        platform = MEGA_DRIVE;
        id = "mega-drive";
        /* translators: known as "Mega Drive" in most of the world */
        name = _("Sega Genesis");
        icon_name = "platform-mega-drive-symbolic";

        set_mime_types ({ "application/x-genesis-rom" });
        set_extensions ({ "gen", "smd", "sgd" });

        filter_categories = CONSOLE;

        metadata_type = typeof (Metadata);
        parser_type = typeof (Parser);
        runner_delegate_type = typeof (RunnerDelegate);
        screen_set_type = typeof (ScreenSet);
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }
}
