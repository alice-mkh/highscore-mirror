// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoyColor.Platform : GameBoy.Platform {
    construct {
        platform = GAME_BOY_COLOR;
        id = "game-boy-color";
        filter_platform = VideoFilterPlatform.GAME_BOY_COLOR;
    }

    public override string get_name (Region region) {
        return _("Game Boy Color");
    }

    public override string[] get_mime_types () {
        return { "application/x-gameboy-color-rom" };
    }

    public override string[] get_extensions () {
        return { "gbc", "cgb" };
    }

#if UI_PROCESS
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
