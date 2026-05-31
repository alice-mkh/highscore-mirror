// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Atari7800.Platform : Highscore.Platform {
    construct {
        platform = ATARI_7800;
        id = "atari-7800";
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.ATARI_7800;
    }

    public override string get_name (Region region) {
        return _("Atari 7800");
    }

    public override string[] get_mime_types () {
        return { "application/x-atari-7800-rom" };
    }

    public override string[] get_extensions () {
        return { "a78" };
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game, Region region) {
        return new ControllerSet (game, region);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }

    public override SnapshotPlatformMetadata? create_snapshot_metadata () {
        return new SnapshotMetadata ();
    }
#endif
}
