// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.AtariLynx.Platform : Highscore.Platform {
    construct {
        platform = ATARI_LYNX;
        id = "atari-lynx";
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.ATARI_LYNX;
    }

    public override string get_name (Region region) {
        return _("Atari Lynx");
    }

    public override string[] get_mime_types () {
        return { "application/x-atari-lynx-rom" };
    }

    public override string[] get_extensions () {
        return { "lnx" };
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game, Region region) {
        return new ControllerSet (game, region);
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
