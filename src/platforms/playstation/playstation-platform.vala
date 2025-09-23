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
    }

    public override PlatformControls create_controls () {
        return new Controls ();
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
}
