// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GameBoyColor.Platform : GameBoy.Platform {
    construct {
        platform = GAME_BOY_COLOR;
        id = "game-boy-color";
        name = _("Game Boy Color");
        icon_name = "platform-game-boy-color-symbolic";
        mime_types = { "application/x-gameboy-color-rom" };
        extensions = { "gbc", "cgb" };
        filter_platform = VideoFilterPlatform.GAME_BOY_COLOR;
    }

#if APP
    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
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
