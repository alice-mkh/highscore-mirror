// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PcEngine.Platform : Highscore.Platform {
    construct {
        platform = PC_ENGINE;
        id = "pc-engine";
        /* translators: known as "PC Engine" in eastern Asia and France */
        name = _("TurboGrafx-16");
        icon_name = "platform-pc-engine-symbolic";

        set_mime_types ({ "application/x-pc-engine-rom" });
        set_extensions ({ "pce" });

        filter_categories = CONSOLE;
    }

    public override PlatformControls create_controls () {
        return new Controls ();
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
