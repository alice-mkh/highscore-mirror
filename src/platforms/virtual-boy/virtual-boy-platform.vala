// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.VirtualBoy.Platform : Highscore.Platform {
    construct {
        platform = VIRTUAL_BOY;
        id = "virtual-boy";
        name = _("Virtual Boy");
        icon_name = "platform-virtual-boy-symbolic";
        mime_types = { "application/x-virtual-boy-rom" };
        extensions = { "vb" };
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.VIRTUAL_BOY;
    }

#if APP
    public override Highscore.ControllerFactory create_controller_factory (Game? game) {
        return new ControllerFactory (game);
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
