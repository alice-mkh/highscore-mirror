// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GameBoyAdvance.Platform : Highscore.Platform {
    construct {
        platform = GAME_BOY_ADVANCE;
        id = "game-boy-advance";
        name = _("Game Boy Advance");
        icon_name = "platform-game-boy-advance-symbolic";
        mime_types = { "application/x-gba-rom" };
        extensions = { "gba", "agb" };
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.GAME_BOY_ADVANCE;

#if APP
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

#if APP
    public override Highscore.ControllerFactory create_controller_factory (Game? game) {
        return new ControllerFactory (game);
    }

    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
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
