// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlayStation.Platform : Highscore.Platform {
    construct {
        platform = PLAYSTATION;
        id = "playstation";
        name = _("PlayStation");
        icon_name = "platform-playstation-symbolic";

        set_mime_types ({ "application/x-cue" });
        set_extensions ({ "bin+cue", "bin+cue+sbi" });

        filter_categories = CONSOLE;

        metadata_type = typeof (Metadata);
        parser_type = typeof (Parser);
        properties_type = typeof (Properties);
        runner_delegate_type = typeof (RunnerDelegate);
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }

    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }
}
