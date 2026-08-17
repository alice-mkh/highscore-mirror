// This file is part of Highscore. License: GPL-3.0-or-later
// vala-lint=skip-file

public class Highscore.GameBoyColor.FirmwareList : Highscore.FirmwareList {
    construct {
        platform = GAME_BOY_COLOR;

        var firmware = new Firmware (
            Hs.GameBoyColorFirmware.CGB_BOOT,
            "cgb_boot",
            _("Game Boy Color (CGB) boot ROM"),
            "cgb_boot.bin"
        );

        firmware.add_version (
            "cgb_boot",
            "dbfce9db9deaa2567f6a84fde55f9680",
            "a3e4f66de88946b57f816eff74a34922f0c1b00f52e34e7fb424f2a7cecf19f00c59119e7497ad46844759ad26c0c0f42a8d9ce70373d38a21a617222dc8222e"
        );

        firmware.add_version (
            "cgb0_boot",
            "7c773f3c0b01cb73bca8e83227287b7f",
            "875696a7271f1fde06b5ec06f0075ef26a7a4d9679c3483d16a980d3140400296635dfb3cf8be67b538cb9d5e4185233d7553603dceacdb1c653c52b60ed7b50"
        );

        firmware.add_version (
            "cgbE_boot",
            "48991ee7b1813d0cba5b099df6578668",
            "af17a4a32fbc8e2cf28a287d61475f24236991a98bdbbae417151b0e2c75675669ce01754a56a65563919673edbd6889c6a7928466a50e27aff1131ab298fc09"
        );

        add_firmware (firmware);

        firmware = new Firmware (
            Hs.GameBoyColorFirmware.CGB_AGB_BOOT,
            "cgb_agb_boot",
            _("Game Boy Advance (CGB-AGB) boot ROM"),
            "cgb_agb_boot.bin"
        );

        firmware.add_version (
            "cgb_agb_boot",
            "e6cefb5f7d352fab6681989763917c73",
            "4bd2129dd097d2ab80d934f1320f239842de9f83ae119bbab1315fe5ddd227e6a738ae961e60d92942d366cd478519a9f52bf8d37f389812d339386dbc286787"
        );

        firmware.add_version (
            "cgb_agb0_boot",
            "a3bdf3d628e58cf6821fe87d3efd51a9",
            "918090925a08e47bdec5a7fab4942396a21b4d945953ae0c045084f7bb561e671b0f4ba4e17e38af78a9166473d5eb8855e5cc445e06e60018e3396cea659e25"
        );

        add_firmware (firmware);
    }
}
