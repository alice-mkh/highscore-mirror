// This file is part of Highscore. License: GPL-3.0+.
// vala-lint=skip-file

public class Highscore.PcEngineCd.FirmwareList : Highscore.FirmwareList {
    construct {
        var firmware = new Firmware ("syscard3", "System Card 3");

        firmware.filename = "syscard3.pce";

        firmware.add_checksum (
            "ff1a674273fe3540ccef576376407d1d",
            "6e771b9f660ae227256ecaf173e1a7e4073c43a606747a4b4550addd96b0ee3876400641069168d370a09a34520104bb7c5c5bc34f78c5c2617dcd472896de18"
        );

        add_firmware (firmware);
    }

    public override async void load (string id, File file, Runner runner) throws Error {
        var proxy = runner.addon_proxy as Proxy;

        if (id == "syscard3")
            yield proxy.set_bios_path (file.get_path ());
    }
}
