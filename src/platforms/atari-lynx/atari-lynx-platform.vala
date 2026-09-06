// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.AtariLynx.Platform : Highscore.Platform {
    construct {
        platform = ATARI_LYNX;
        id = "atari-lynx";
        name = _("Atari Lynx");
        icon_name = "platform-atari-lynx-symbolic";
        mime_types = { "application/x-atari-lynx-rom" };
        extensions = { "lnx" };
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.ATARI_LYNX;
    }

#if APP
    public override Highscore.ControllerFactory create_controller_factory (Game? game) {
        return new ControllerFactory (game);
    }

    public override GameMetadata? create_metadata () {
        return new Metadata.empty ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }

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
