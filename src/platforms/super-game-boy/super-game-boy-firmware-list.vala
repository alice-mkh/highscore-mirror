// This file is part of Highscore. License: GPL-3.0-or-later
// vala-lint=skip-file

public class Highscore.SuperGameBoy.FirmwareList : Highscore.FirmwareList {
    construct {
        platform = SUPER_GAME_BOY;

        var sgb_firmware = new Firmware ("sgb", _("Super Game Boy ROM"));

        sgb_firmware.filename = "sgb.sfc";

        // Super Game Boy (Japan)
        sgb_firmware.add_version (
            "jp",
            "6a702a9c6c110863ace946321b871632",
            "bee107ca31861cdfc796bf4daefc7c7c88044b6fd822f93d1d027fc8d104451a836de387e40f36836a26d845e3121a48cf2f36ba3c3f8cf96e948952ff0ca975"
        );
        // Super Game Boy (Japan, USA) (Beta)
        sgb_firmware.add_version (
            "beta",
            "f05798e84dc37c9d9ca250376a3b9fb4",
            "18f546b7c6e130ea8951d5155dd5a7451c7e46bf156369c9b7eb155273a3220dd37a340870429229eca44f37f5bb9121a4416174f477c3fc314e5411741d72ea"
        );
        // Super Game Boy (Japan, USA) (Rev 1)
        sgb_firmware.add_version (
            "rev1",
            "a4d4d35c827aedbda3eece1af0b57902",
            "0a72fd9b664e012319b1498e4c834d9ea072d542bde478883d372fe6c324ca808fd248cf738c53aa94a663adebda4561b51a75e8c8ed3c0cccd5d7b056d13af1"
        );
        // Super Game Boy (World) (Rev 2)
        sgb_firmware.add_version (
            "rev2",
            "b15ddb15721c657d82c5bab6db982ee9",
            "75126075c45a2ce56b1312c7d089dfa0656f959594e07d5b47e660874d113cc439b81db524c739e8e4cf0bebe448c857296edb0ae6696f79ac24520d01b40d2d"
        );

        add_firmware (sgb_firmware);

        var sgb2_firmware = new Firmware ("sgb2", _("Super Game Boy 2 ROM"));

        sgb2_firmware.filename = "sgb2.sfc";

        // Super Game Boy 2 (Japan).sfc
        sgb2_firmware.add_version (
            "sgb2",
            "8ecd73eb4edf7ed7e81aef1be80031d5",
            "ce8511a6b24e66482515ca073000d82f40cf2b0c4b567b6eeee089aba1d3dbb913cac84db8c8ef621b23f98d4a584e6fb6321d5ed10d34f5aff7facb904e5074"
        );

        add_firmware (sgb2_firmware);
    }

    public override async void load (string id, File file, Runner runner) throws Error {
        var proxy = runner.get_platform_proxy (SUPER_GAME_BOY) as Proxy;

        if (id == "sgb")
            yield proxy.set_bios_path (SGB, file.get_path ());
        if (id == "sgb2")
            yield proxy.set_bios_path (SGB2, file.get_path ());
    }

    public override async Firmware[] get_used_firmware (Runner runner) throws Error {
        var proxy = runner.get_platform_proxy (SUPER_GAME_BOY) as Proxy;

        switch (yield proxy.get_used_bios ()) {
            case SGB:
                return { get_firmware ("sgb") };
            case SGB2:
                return { get_firmware ("sgb2") };
            default:
                assert_not_reached ();
        }
    }
}
