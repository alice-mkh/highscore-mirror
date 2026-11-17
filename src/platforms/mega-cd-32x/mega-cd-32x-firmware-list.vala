// This file is part of Highscore. License: GPL-3.0+.
// vala-lint=skip-file

public class Highscore.MegaCd32X.FirmwareList : MegaCd.FirmwareList {
    construct {
        platform = MEGA_CD_32X;

        var firmware_32x = new MegaDrive32X.FirmwareList ();

        foreach (var f in firmware_32x.list_firmware ())
            add_firmware_for_platform (f, firmware_32x.platform);
    }
}
