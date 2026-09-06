// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.Fds.Platform : Nes.Platform {
    construct {
        platform = FAMICOM_DISK_SYSTEM;
        id = "fds";
        name = _("Famicom Disk System");
        icon_name = "platform-fds-symbolic";
        mime_types = { "application/x-fds-disk" };
        extensions = { "fds" };
    }

#if APP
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
