// This file is part of Highscore. License: GPL-3.0-or-later
// vala-lint=skip-file

public class Highscore.SegaSaturn.FirmwareList : Highscore.FirmwareList {
    construct {
        var jp_firmware = new Firmware ("sega_101", "BIOS (Japan)");

        jp_firmware.filename = "sega_101.bin";

        jp_firmware.add_checksum (
            "85ec9ca47d8f6807718151cbcca8b964",
            "0516cc3deec97a6f2c0d1e08f68eec0331a90ba8697252357ea6b9a38974822a205860d7ff50f1cc345edd4bf7c41aa6ab1067c8cbc5aed3283b55641c1bc446"
        );

        add_firmware (jp_firmware);

        var us_eu_firmware = new Firmware ("mpr-17933", "BIOS (US / EU)");

        us_eu_firmware.filename = "mpr-17933.bin";

        us_eu_firmware.add_checksum (
            "3240872c70984b6cbfda1586cab68dbe",
            "bb6bef1a0d710494a50776fb8c14ff7b5e87d2e177ac129846d77c8a5dd3395b71a3b24a057fae3014de5ae50acc056f45c3abd4bf1aa549b44b72eee145c25e"
        );

        add_firmware (us_eu_firmware);
    }

    public override async void load (string id, File file, Runner runner) throws Error {
        var proxy = runner.platform_proxy as Proxy;

        if (id == "sega_101")
            yield proxy.set_bios_path (JP, file.get_path ());
        if (id == "mpr-17933")
            yield proxy.set_bios_path (US_EU, file.get_path ());
    }
}
