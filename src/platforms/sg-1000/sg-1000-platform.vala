// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Sg1000.Platform : Highscore.Platform {
    construct {
        platform = SG1000;
        id = "sg-1000";
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.SG1000;
    }

    public override string get_name (Region region) {
        return _("SG-1000");
    }

    public override string[] get_mime_types () {
        return { "application/x-sg1000-rom" };
    }

    public override string[] get_extensions () {
        return { "sg" };
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game, Region region) {
        return new ControllerSet (game, region);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }
#endif
}
