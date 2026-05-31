// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NintendoDs.Platform : Highscore.Platform {
    construct {
        platform = NINTENDO_DS;
        id = "nintendo-ds";
        filter_categories = HANDHELD;
        filter_platform = VideoFilterPlatform.NINTENDO_DS;

#if UI_PROCESS
        add_color_correction_preference (new ColorCorrectionPreference (
            NINTENDO_DS,
            "color-correction-mode",
            _("Nintendo DS"),
            typeof (ColorCorrectionMode),
            value => ((ColorCorrectionMode) value).get_display_name (),
            ColorCorrectionMode.bind_settings
        ));
#endif
    }

    public override string get_name (Region region) {
        return _("Nintendo DS");
    }

    public override string[] get_mime_types () {
        return { "application/x-nintendo-ds-rom" };
    }

    public override string[] get_extensions () {
        return { "nds" };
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

    public override SnapshotPlatformMetadata? create_snapshot_metadata () {
        return new SnapshotMetadata ();
    }
#endif
}
