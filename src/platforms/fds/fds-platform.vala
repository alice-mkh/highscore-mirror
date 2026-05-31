// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Fds.Platform : Nes.Platform {
    construct {
        platform = FAMICOM_DISK_SYSTEM;
        id = "fds";
    }

    public override string get_name (Region region) {
        return _("Famicom Disk System");
    }

    public override string get_icon_name (Region region) {
        return "platform-fds-symbolic";
    }

    public override string[] get_mime_types () {
        return { "application/x-fds-disk" };
    }

    public override string[] get_extensions () {
        return { "fds" };
    }

#if UI_PROCESS
    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }
#endif
}
