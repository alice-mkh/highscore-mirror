// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive.Platform : Highscore.Platform {
    construct {
        platform = MEGA_DRIVE;
        id = "mega-drive";
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.MEGA_DRIVE;
    }

    public override string get_name () {
        var region = RegionUtils.get_current ();

        if (region == NORTH_AMERICA)
            return _("Sega Genesis");

        return _("Mega Drive");
    }

    public override string[] get_mime_types () {
        return { "application/x-genesis-rom" };
    }

    public override string[] get_extensions () {
        return { "gen", "smd", "sgd" };
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game, Region region) {
        return new ControllerSet (game, region);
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
#endif
}
