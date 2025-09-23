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

        set_mime_types ({ "application/x-n64-rom" });
        set_extensions ({ "nes", "nez", "unf", "unif" });

        filter_categories = CONSOLE;
    }

    public override PlatformControls create_controls () {
        return new Controls ();
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }
}
