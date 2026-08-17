// This file is part of Highscore. License: GPL-3.0-or-later
// vala-lint=skip-file

public class Highscore.GameBoy.FirmwareList : Highscore.FirmwareList {
    construct {
        platform = GAME_BOY;

        var firmware = new Firmware (
            Hs.GameBoyFirmware.DMG_BOOT,
            "dmg_boot",
            _("DMG boot ROM"),
            "dmg_boot.bin"
        );

        firmware.add_version (
            "dmg_boot",
            "32fbbd84168d3482956eb3c5051637f5",
            "4be30b3614247df7a4cc32a5ce442a141e9dda82b7970efb935648153b5eb9d925c8688a616e66c3fd6a910e6d273d5985fe711f65ee15c78051c303a69b4e44"
        );

        firmware.add_version (
            "dmg0_boot",
            "a8f84a0ac44da5d3f0ee19f9cea80a8c",
            "bffc9962601e576dcd0cad1f1fed6a3964081297e1f3e6a7d3f5875a6f1eb38ced43a5ca54ae653446888e58ae8ddadd792868e29d4d5a0121f65c8842590d6e"
        );

        add_firmware (firmware);
    }
}
