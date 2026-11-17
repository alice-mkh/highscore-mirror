// This file is part of Highscore. License: GPL-3.0+.
// vala-lint=skip-file

public class Highscore.MegaDrive32X.FirmwareList : Highscore.FirmwareList {
    construct {
        platform = MEGA_DRIVE_32X;

        var m68k_firmware = new Firmware (
            Hs.MegaDrive32XFirmware.M68K,
            "m68k",
            _("Motorola 68000 BIOS"),
            "32X_G_BIOS.BIN"
        );

        m68k_firmware.add_version (
            "us",
            "6a5433f6a132a2b683635819a6dcf085",
            "82438f34db1c5328ba2730bcee5ba302bf34c71a7fb181c00857660abe1ede2073e40cbad342d6e2134b98be89f8ce50503b014ad2ea4ad66a71dd8b48359b85"
        );

        add_firmware (m68k_firmware);

        var primary_sh2_firmware = new Firmware (
            Hs.MegaDrive32XFirmware.SH2_PRIMARY,
            "sh2-primary",
            _("Primary SH2 BIOS"),
            "32X_M_BIOS.BIN"
        );

        primary_sh2_firmware.add_version (
            "us",
            "f88354ec482be09aeccd76a97bb75868",
            "8c446a48ddc11cdfeb32a528150d870205251de3bea9b1fd459ea85a5f692c53da0d396bd812c6beee2fc2d1d0fb1dda0cbabf536a92e1789e123f7a478128c1"
        );

        add_firmware (primary_sh2_firmware);

        var secondary_sh2_firmware = new Firmware (
            Hs.MegaDrive32XFirmware.SH2_SECONDARY,
            "sh2-secondary",
            _("Secondary SH2 BIOS"),
            "32X_S_BIOS.BIN"
        );

        secondary_sh2_firmware.add_version (
            "us",
            "7f041b6a55cd7423a6c08a219335269e",
            "84475edd39605fe5d3160e4a1804cb9d096f5bb3f61d4d56d374d743c8ecbb10286ad0e71d85950d92069bf6018f8b7489719793c3ef94fda34d4e3a9e178477"
        );

        add_firmware (secondary_sh2_firmware);
    }
}
