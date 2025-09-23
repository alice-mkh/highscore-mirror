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

        runner_delegate_type = typeof (RunnerDelegate);
        snapshot_metadata_type = typeof (SnapshotMetadata);
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }
}
