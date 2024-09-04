// This file is part of Highscore. License: GPL-3.0-or-later
// vala-lint=skip-file

public class Highscore.PlayStation.FirmwareList : Highscore.FirmwareList {
    construct {
        var jp_firmware = new Firmware ("scph5500", "BIOS (Japan)");

        jp_firmware.filename = "scph5500.bin";

        jp_firmware.add_checksum (
            "8dd7d5296a650fac7319bce665a6a53c",
            "45afbc30b189ee84db54f329b61dea51336b5b38c47a0f0a7035edfaeb61981c8c8babdb6c8d743f7e7b6a05b8c6bd4e73e4f7a4a81fa459107407eceae345d7"
        );

        add_firmware (jp_firmware);

        var us_firmware = new Firmware ("scph5501", "BIOS (US)");

        us_firmware.filename = "scph5501.bin";

        us_firmware.add_checksum (
            "490f666e1afb15b7362b406ed1cea246",
            "6fb786f2bc77c29a52999d23f85d3ebf8dc0a23e849ab4ec5cd3c7cca42055332004263f674152846fc0cb1500f67d52a1ec244a8224b59e48b245c6adb4d5fb"
        );

        add_firmware (us_firmware);

        var eu_firmware = new Firmware ("scph5502", "BIOS (Europe)");

        eu_firmware.filename = "scph5502.bin";

        eu_firmware.add_checksum (
            "32736f17079d0b2b7024407c39bd3050",
            "45d3c9549030a187ce174f222238637c534a4b17eb28047a02aaa9c05f002f68a9724392d03800294e1246de86386de2ef00a242c7306dd6aaa50b41906ae76a"
        );

        add_firmware (eu_firmware);
    }

    public override async void load (string id, File file, Runner runner) throws Error {
        var proxy = runner.platform_proxy as Proxy;

        if (id == "scph5500")
            yield proxy.set_bios_path (JP, file.get_path ());
        if (id == "scph5501")
            yield proxy.set_bios_path (US, file.get_path ());
        if (id == "scph5502")
            yield proxy.set_bios_path (EU, file.get_path ());
    }
}
