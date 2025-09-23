// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WonderSwan.Platform : Highscore.Platform {
    construct {
        platform = WONDERSWAN;
        id = "wonderswan";
        name = _("WonderSwan");
        icon_name = "platform-wonderswan-symbolic";

        set_mime_types ({
            "application/x-wonderswan-rom",
            "application/x-wonderswan-color-rom",
        });
        set_extensions ({ "ws", "wsc" });

        filter_categories = HANDHELD;

        screen_set_type = typeof (ScreenSet);
    }

    public override PlatformControls create_controls () {
        return new Controls ();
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
}
