// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Fds.Platform : Nes.Platform {
    public Platform (Nes.Platform parent) {
        Object (parent: parent);
    }

    construct {
        platform = FAMICOM_DISK_SYSTEM;
        id = "fds";
        /* translators: only released in eastern Asia */
        name = _("Famicom Disk System");
        icon_name = "platform-fds-symbolic";

        set_mime_types ({ "application/x-fds-disk" });
        set_extensions ({ "fds" });

        runner_delegate_type = typeof (RunnerDelegate);
    }

    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }
}
