// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Nintendo64.Platform : Highscore.Platform {
    construct {
        platform = NINTENDO_64;
        id = "nintendo-64";
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.NINTENDO_64;
    }

    public override string get_name (Region region) {
        return _("Nintendo 64");
    }

    public override string[] get_mime_types () {
        return { "application/x-n64-rom" };
    }

    public override string[] get_extensions () {
        return { "n64", "z64", "v64" };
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

    public override PlatformPerformanceGroup? create_performance_group () {
        return new PerformanceGroup (this);
    }

    public override PlatformProperties? create_properties (Game game) {
        return new Properties (game);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }
#endif
}
