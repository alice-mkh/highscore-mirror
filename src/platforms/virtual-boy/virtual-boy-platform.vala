// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.VirtualBoy.Platform : Highscore.Platform {
    construct {
        platform = VIRTUAL_BOY;
        id = "virtual-boy";
        name = _("Virtual Boy");
        icon_name = "platform-virtual-boy-symbolic";

        set_mime_types ({ "application/x-virtual-boy-rom" });
        set_extensions ({ "vb" });

        filter_categories = HANDHELD;

        runner_delegate_type = typeof (RunnerDelegate);
        screen_set_type = typeof (ScreenSet);
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }
}
