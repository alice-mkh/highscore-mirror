// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Sg1000.Platform : Highscore.Platform {
    construct {
        platform = SG1000;
        id = "sg-1000";
        name = _("SG-1000");
        icon_name = "platform-sg-1000-symbolic";

        set_mime_types ({ "application/x-sg1000-rom" });
        set_extensions ({ "sg" });

        filter_categories = CONSOLE;
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }
}
