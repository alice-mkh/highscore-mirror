// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoyAdvance.Platform : Highscore.Platform {
    construct {
        platform = GAME_BOY_ADVANCE;
        id = "game-boy-advance";
        name = _("Game Boy Advance");
        icon_name = "platform-game-boy-advance-symbolic";

        set_mime_types ({ "application/x-gba-rom" });
        set_extensions ({ "gba", "agb" });

        filter_categories = HANDHELD;

        screen_set_type = typeof (ScreenSet);

        add_color_correction_preference (new ColorCorrectionPreference (
            this,
            "color-correction-mode",
            null,
            typeof (ColorCorrectionMode),
            value => ((ColorCorrectionMode) value).get_display_name (),
            ColorCorrectionMode.bind_settings
        ));
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }
}
