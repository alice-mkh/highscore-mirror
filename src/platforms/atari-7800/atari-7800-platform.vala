// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Atari7800.Platform : Highscore.Platform {
    construct {
        platform = ATARI_7800;
        id = "atari-7800";
        name = _("Atari 7800");
        icon_name = "platform-atari-7800-symbolic";

        set_mime_types ({ "application/x-atari-7800-rom" });
        set_extensions ({ "a78" });

        filter_categories = CONSOLE;
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }

    public override SnapshotPlatformMetadata? create_snapshot_metadata () {
        return new SnapshotMetadata ();
    }
}
