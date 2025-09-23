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

        runner_delegate_type = typeof (RunnerDelegate);
        snapshot_metadata_type = typeof (SnapshotMetadata);
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }
}
