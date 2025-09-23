// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.AtariLynx.Platform : Highscore.Platform {
    construct {
        platform = ATARI_LYNX;
        id = "atari-lynx";
        name = _("Atari Lynx");
        icon_name = "platform-atari-lynx-symbolic";

        set_mime_types ({ "application/x-atari-lynx-rom" });
        set_extensions ({ "lnx" });

        filter_categories = HANDHELD;

        screen_set_type = typeof (ScreenSet);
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

    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }
}
