// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Nes.Platform : Highscore.Platform {
    construct {
        platform = NES;
        id = "nes";
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.NES;
    }

    public override string get_name () {
        var region = RegionUtils.get_current ();

        if (region == ASIA)
            return _("Famicom");

        /* translators: "Nintendo (NES)" is used instead of
           "Nintendo Entertainment System" because the
           full name doesn't fit into the sidebar */
        return _("Nintendo (NES)");
    }

    public override string get_icon_name () {
        var region = RegionUtils.get_current ();

        if (region == ASIA)
            return "platform-famicom-symbolic";

        return "platform-nes-symbolic";
    }

    public override string[] get_mime_types () {
        return { "application/x-nes-rom" };
    }

    public override string[] get_extensions () {
        return { "nes", "nez" };
    }

#if UI_PROCESS
    public override PlatformControllerSet create_controller_set (Game? game, Region region) {
        return new ControllerSet (game, region);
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
#endif
}
