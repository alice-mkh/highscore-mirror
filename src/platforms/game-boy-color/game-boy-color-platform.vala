// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoyColor.Platform : GameBoy.Platform {
    construct {
        platform = GAME_BOY_COLOR;
        id = "game-boy-color";
        name = _("Game Boy Color");
        // TODO have a unique icon
        icon_name = "platform-game-boy-symbolic";
        filter_categories = HANDHELD | CONSOLE;
        filter_platform = GAME_BOY_COLOR;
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
