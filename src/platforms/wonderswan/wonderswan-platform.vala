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

        metadata_type = typeof (Metadata);
        parser_type = typeof (Parser);
        runner_delegate_type = typeof (RunnerDelegate);
        screen_set_type = typeof (ScreenSet);
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }
}
