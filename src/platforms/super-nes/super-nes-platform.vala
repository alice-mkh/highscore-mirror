// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SuperNes.Platform : Highscore.Platform {
    construct {
        platform = SUPER_NES;
        id = "snes";
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.SUPER_NES;
    }

    public override string get_name () {
        var region = RegionUtils.get_current ();

        if (region == ASIA)
            return _("Super Famicom");

        /* translators: "Super Nintendo (SNES)" is used instead of
           "Super Nintendo Entertainment System" because the full name
           doesn't fit into the sidebar */
        return _("Super Nintendo (SNES)");
    }

    public override string[] get_mime_types () {
        return { "application/vnd.nintendo.snes.rom" };
    }

    public override string[] get_extensions () {
        return { "sfc", "smc" };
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
