// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PcEngine.Platform : Highscore.Platform {
    construct {
        platform = PC_ENGINE;
        id = "pc-engine";

        var region = RegionUtils.get_current ();
        if (region == ASIA || region == FRANCE) {
            name = _("PC Engine");
            icon_name = "platform-pc-engine-symbolic";
        } else {
            if (region == EUROPE)
                name = _("TurboGrafx");
            else
                name = _("TurboGrafx-16");

            icon_name = "platform-turbografx-16-symbolic";
        }

        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.PC_ENGINE;
    }

    public override string[] get_mime_types () {
        return { "application/x-pc-engine-rom" };
    }

    public override string[] get_extensions () {
        return { "pce" };
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game) {
        return new ControllerSet (game);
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
#endif
}
