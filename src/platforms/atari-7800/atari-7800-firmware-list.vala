// This file is part of Highscore. License: GPL-3.0-or-later
// vala-lint=skip-file

public class Highscore.Atari7800.FirmwareList : Highscore.FirmwareList {
    construct {
        platform = ATARI_7800;

        var firmware = new Firmware (
            Hs.Atari7800Firmware.NORTH_AMERICA,
            "us",
            _("Atari 7800 BIOS (US)"),
            "7800 BIOS (U).rom"
        );

        firmware.add_version (
            "us",
            "0763f1ffb006ddbe32e52d497ee848ae",
            "b6551ddaaac97da2dbcc673d9736a625c34f35d1a055eb0f8b249c678a37f9867744081ee7faa0a96915b87fa6c03a964214d6eea73a807591efc422c6ae44e7"
        );

        add_firmware (firmware);

        firmware = new Firmware (
            Hs.Atari7800Firmware.EUROPE,
            "eu",
            _("Atari 7800 BIOS (EU)"),
            "7800 BIOS (E).rom"
        );

        firmware.add_version (
            "eu",
            "397bb566584be7b9764e7a68974c4263",
            "1fe54e14a0f6d9cdbae97fba709400be14f0dd79ffea2977242623d78fc7257f9ae556be104f0791b46430dd93a3743c78909fa0944a6e852a6db44b2eb5609c"
        );

        add_firmware (firmware);
    }
}
