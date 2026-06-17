// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PcEngine.Platform : Highscore.Platform {
    construct {
        platform = PC_ENGINE;
        id = "pc-engine";
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.PC_ENGINE;
    }

    public override string get_name () {
        var region = RegionUtils.get_current ();

        if (region == ASIA || region == FRANCE)
            return _("PC Engine");

        if (region == EUROPE)
            return _("TurboGrafx");

        return _("TurboGrafx-16");
    }

    public override string get_icon_name () {
        var region = RegionUtils.get_current ();

        if (region == ASIA || region == FRANCE)
            return "platform-pc-engine-symbolic";

        return "platform-turbografx-16-symbolic";
    }

    public override string[] get_mime_types () {
        return { "application/x-pc-engine-rom" };
    }

    public override string[] get_extensions () {
        return { "pce" };
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game, Region region) {
        return new ControllerSet (game, region);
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
