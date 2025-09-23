// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Atari2600.Platform : Highscore.Platform {
    construct {
        platform = ATARI_2600;
        id = "atari-2600";
        name = _("Atari 2600");
        icon_name = "platform-atari-2600-symbolic";

        set_mime_types ({ "application/x-atari-2600-rom" });
        set_extensions ({ "a26" });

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
