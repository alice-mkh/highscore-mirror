// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SegaSaturn.Platform : Highscore.Platform {
    construct {
        platform = SEGA_SATURN;
        id = "sega-saturn";
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.SEGA_SATURN;
    }

    public override string get_name (Region region) {
        return _("Sega Saturn");
    }

    public override string[] get_mime_types () {
        return { "application/x-cue", "application/x-mame-chd" };
    }

    public override string[] get_extensions () {
        return { "bin+cue", "chd" };
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game, Region region) {
        return new ControllerSet (game, region);
    }

    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }

    public override GameMetadata? create_metadata () {
        return new Metadata.empty ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }

    public override PlatformProperties? create_properties (Game game) {
        return new Properties (game);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }
#endif
}
