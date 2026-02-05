// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive.Platform : Highscore.Platform {
    construct {
        platform = MEGA_DRIVE;
        id = "mega-drive";
        /* translators: known as "Mega Drive" in most of the world */
        name = _("Sega Genesis");
        icon_name = "platform-mega-drive-symbolic";
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.MEGA_DRIVE;
    }

    public override string[] get_mime_types () {
        return { "application/x-genesis-rom" };
    }

    public override string[] get_extensions () {
        return { "gen", "smd", "sgd" };
    }

    public override PlatformControllerSet create_controller_set (Game? game) {
        return new ControllerSet (game);
    }

    public override GameMetadata? create_metadata () {
        return new Metadata.empty ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }
}
