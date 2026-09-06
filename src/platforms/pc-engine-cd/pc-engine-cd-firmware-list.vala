// This file is part of Highscore. License: GPL-3.0-or-later
// vala-lint=skip-file

internal class Highscore.PcEngineCd.FirmwareList : Highscore.FirmwareList {
    construct {
        platform = PC_ENGINE_CD;

        var firmware = new Firmware (
            Hs.PcEngineCdFirmware.SYSTEM_CARD_3_0,
            "syscard3",
            _("System Card 3.0 ROM"),
            "syscard3.pce"
        );

        // Without header
        firmware.add_version (
            "headerless",
            "38179df8f4ac870017db21ebcbf53114",
            "7880d3adf175ce7423e861cfc4f70d7493a89bb7950340732359f0c9bd9eacf8823602b4ad1217f2c42884f2b226ac8a461c39913bfef390c259bf88d0214040"
        );

        // With header
        firmware.add_version (
            "headered",
            "ff1a674273fe3540ccef576376407d1d",
            "6e771b9f660ae227256ecaf173e1a7e4073c43a606747a4b4550addd96b0ee3876400641069168d370a09a34520104bb7c5c5bc34f78c5c2617dcd472896de18"
        );

        add_firmware (firmware);
    }
}
