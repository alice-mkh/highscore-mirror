// This file is part of Highscore. License: GPL-3.0-or-later
// vala-lint=skip-file

internal class Highscore.AtariLynx.FirmwareList : Highscore.FirmwareList {
    construct {
        platform = ATARI_LYNX;

        var firmware = new Firmware (
            Hs.AtariLynxFirmware.BOOT_ROM,
            "lynxboot",
            _("Lynx boot ROM"),
            "lynxboot.img"
        );

        firmware.add_version (
            "lynx",
            "fcd403db69f54290b51035d82f835e7b",
            "d7d0f9379dcefc253127357fbf7fafce9c630878f3ff987b19692fdbafb6419490c8320f192f6eb0933f68add413537cee7cc31e9c01c9ab8c478bc1167f1575"
        );

        add_firmware (firmware);
    }
}
