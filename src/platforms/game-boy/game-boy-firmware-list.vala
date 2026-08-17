// This file is part of Highscore. License: GPL-3.0-or-later
// vala-lint=skip-file

public class Highscore.GameBoy.FirmwareList : Highscore.FirmwareList {
    construct {
        platform = GAME_BOY;

        var firmware = new Firmware (
            Hs.GameBoyFirmware.DMG_BOOT,
            "dmg_boot",
            _("Game Boy (DMG) boot ROM"),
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

        firmware = new Firmware (
            Hs.GameBoyFirmware.MGB_BOOT,
            "mgb_boot",
            _("Game Boy Pocket (MGB) boot ROM"),
            "mgb_boot.bin"
        );

        firmware.add_version (
            "mgb_boot",
            "71a378e71ff30b2d8a1f02bf5c7896aa",
            "23f8ad99db36fca2dbc4078495796d48a147997ad66a2cdd10dfb84e014618591c0fc50dff27d073b75d8fdd0d4c5f9e9cba7dce94b3cf64e76c32e690da3f06"
        );

        add_firmware (firmware);
    }
}
