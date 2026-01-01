// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoyColor.Platform : GameBoy.Platform {
    construct {
        platform = GAME_BOY_COLOR;
        id = "game-boy-color";
        name = _("Game Boy Color");
        icon_name = "platform-game-boy-color-symbolic";
        filter_categories = HANDHELD | CONSOLE;
        filter_platform = VideoFilterPlatform.GAME_BOY_COLOR;

        // Copy of the GBA setting for games that can run in GBA mode
        add_color_correction_preference (new ColorCorrectionPreference (
            GAME_BOY_ADVANCE,
            "color-correction-mode",
            _("Game Boy Advance"),
            typeof (GameBoyAdvance.ColorCorrectionMode),
            value => ((GameBoyAdvance.ColorCorrectionMode) value).get_display_name (),
            GameBoyAdvance.ColorCorrectionMode.bind_settings
        ));
    }

    public override string[] get_mime_types () {
        return { "application/x-gameboy-color-rom" };
    }

    public override string[] get_extensions () {
        return { "gbc", "cgb" };
    }

    public override Highscore.ScreenSet? create_screen_set (
        Highscore.ScreenSet.Mode mode,
        Game game,
        Runner? runner,
        Snapshot? snapshot
    ) requires (runner != null || snapshot != null) {
        return new ScreenSet (mode, game, runner, snapshot);
    }
}
