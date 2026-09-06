// This file is part of Highscore. License: GPL-3.0-or-later
// vala-lint=skip-file

internal class Highscore.GameBoyAdvance.FirmwareList : Highscore.FirmwareList {
    construct {
        platform = GAME_BOY_ADVANCE;

        var firmware = new Firmware (
            Hs.GameBoyAdvanceFirmware.BIOS,
            "gba",
            _("Game Boy Advance BIOS"),
            "gba_bios.bin"
        );

        firmware.add_version (
            "gba",
            "a860e8c0b6d573d191e4ec7db1b1e4f6",
            "88aee4b4ed6b9d4ce42993dd14b0f542fd496807e5693bad8efcaa24e55c1da79d502653e4e52c0f48a2c198aa35706a852b1adc9dbef8a44d8a3aa4f31517fd"
        );

        add_firmware (firmware);
    }
}
