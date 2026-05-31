// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoyAdvance.Platform : Highscore.Platform {
    construct {
        platform = GAME_BOY_ADVANCE;
        id = "game-boy-advance";
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.GAME_BOY_ADVANCE;

#if UI_PROCESS
        add_color_correction_preference (new ColorCorrectionPreference (
            GAME_BOY_ADVANCE,
            "color-correction-mode",
            _("Game Boy Advance"),
            typeof (ColorCorrectionMode),
            value => ((ColorCorrectionMode) value).get_display_name (),
            ColorCorrectionMode.bind_settings
        ));
#endif
    }

    public override string get_name (Region region) {
        return _("Game Boy Advance");
    }

    public override string[] get_mime_types () {
        return { "application/x-gba-rom" };
    }

    public override string[] get_extensions () {
        return { "gba", "agb" };
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game, Region region) {
        return new ControllerSet (game, region);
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
