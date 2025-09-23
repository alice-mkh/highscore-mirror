// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MegaDrive.Platform : Highscore.Platform {
    construct {
        platform = MEGA_DRIVE;
        id = "mega-drive";
        /* translators: known as "Mega Drive" in most of the world */
        name = _("Sega Genesis");
        icon_name = "platform-mega-drive-symbolic";

        set_mime_types ({ "application/x-genesis-rom" });
        set_extensions ({ "gen", "smd", "sgd" });

        filter_categories = CONSOLE;
    }

    public override PlatformControls create_controls () {
        return new Controls ();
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

    public override Highscore.ScreenSet? create_screen_set (
        Highscore.ScreenSet.Mode mode,
        Game game,
        Runner? runner,
        Snapshot? snapshot
    ) requires (runner != null || snapshot != null) {
        return new ScreenSet (mode, game, runner, snapshot);
    }
}
