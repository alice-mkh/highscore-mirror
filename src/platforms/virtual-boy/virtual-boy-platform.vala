// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.VirtualBoy.Platform : Highscore.Platform {
    construct {
        platform = VIRTUAL_BOY;
        id = "virtual-boy";
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.VIRTUAL_BOY;
    }

    public override string get_name (Region region) {
        return _("Virtual Boy");
    }

    public override string[] get_mime_types () {
        return { "application/x-virtual-boy-rom" };
    }

    public override string[] get_extensions () {
        return { "vb" };
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game, Region region) {
        return new ControllerSet (game, region);
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }

    public override Highscore.ScreenSet? create_screen_set (
        Highscore.ScreenSet.Mode mode,
        Game game,
        Runner? runner,
        Snapshot? snapshot
    ) requires (runner != null || snapshot != null) {
        return new ScreenSet (mode, game, runner, snapshot);
    }
#endif
}
