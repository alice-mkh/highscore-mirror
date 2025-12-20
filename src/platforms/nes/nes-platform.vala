// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Nes.Platform : Highscore.Platform {
    construct {
        platform = NES;
        id = "nes";
        /* translators: known as "Famicom" in eastern Asia. "Nintendo (NES)"
           is used instead of "Nintendo Entertainment System" because the
           full name doesn't fit into the sidebar */
        name = _("Nintendo (NES)");
        /* translators: "NES" is known as "Famicom" in eastern Asia. This string
           must be *exactly* "nes" or "famicom" depending on which name you use
           elsewhere. This string selects an icon and only those two values are
           allowed. */
        icon_name = "platform-%s-symbolic".printf (_("nes"));
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.NES;
    }

    public override string[] get_mime_types () {
        return { "application/x-nes-rom" };
    }

    public override string[] get_extensions () {
        return { "nes", "nez", "unf", "unif" };
    }

    public override PlatformControllerSet create_controller_set () {
        return new ControllerSet ();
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
