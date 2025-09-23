// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SuperNes.Platform : Highscore.Platform {
    construct {
        platform = SUPER_NES;
        id = "snes";
        /* translators: known as "Super Famicom" in eastern Asia.
           "Super Nintendo (SNES)" is used instead of
           "Super Nintendo Entertainment System" because the full name
           doesn't fit into the sidebar */
        name = _("Super Nintendo (SNES)");
        icon_name = "platform-snes-symbolic";

        set_mime_types ({ "application/vnd.nintendo.snes.rom" });
        set_extensions ({ "sfc", "smc" });

        filter_categories = CONSOLE;
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }
}
