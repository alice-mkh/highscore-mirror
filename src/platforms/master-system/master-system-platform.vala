// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MasterSystem.Platform : Highscore.Platform {
    construct {
        platform = MASTER_SYSTEM;
        id = "master-system";
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.MASTER_SYSTEM;
    }

    public override string get_name () {
        var region = RegionUtils.get_current ();

        if (region == ASIA)
            return _("Sega Mark III");

        return _("Master System");
    }

    public override string[] get_mime_types () {
        return { "application/x-sms-rom" };
    }

    public override string[] get_extensions () {
        return { "sms" };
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

    public override PlatformProperties? create_properties (Game game) {
        return new Properties (game);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }

    public override SnapshotPlatformMetadata? create_snapshot_metadata () {
        return new SnapshotMetadata ();
    }
#endif
}
