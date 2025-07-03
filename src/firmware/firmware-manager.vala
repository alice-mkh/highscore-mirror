// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.FirmwareManager : Object {
    private static FirmwareManager? instance;

    private FirmwareList[] lists;
    private Firmware[] all_firmware;
    private HashTable<Platform, FirmwareList?> platform_to_list;

    private FirmwareManager () {}

    construct {
        platform_to_list = new HashTable<Platform, FirmwareList?> (
            Platform.hash, Platform.equal
        );
        lists = {};
        all_firmware = {};

        var platforms = PlatformRegister.get_register ().get_all_platforms (
            INCLUDE_ADAPTERS
        );

        foreach (var platform in platforms) {
            var type = platform.firmware_list_type;
            if (type == Type.NONE)
                continue;

            var list = Object.new (type, platform: platform) as FirmwareList;

            lists += list;
            platform_to_list[platform] = list;
        }

        foreach (var list in lists) {
            var firmware = list.list_firmware ();

            foreach (var f in firmware)
                all_firmware += f;
        }
    }

    public static FirmwareManager? get_instance () {
        if (instance == null)
            instance = new FirmwareManager ();

        return instance;
    }

    public FirmwareList? get_list_for_platform (Platform platform, bool include_parent = true) {
        if (platform in platform_to_list)
            return platform_to_list[platform];

        if (include_parent) {
            var parents = platform.get_parents ();

            foreach (var parent in parents) {
                if (parent in platform_to_list)
                    return platform_to_list[parent];
            }
        }

        return null;
    }

    public Firmware[] list_firmware_for_platform_and_adapters (Platform platform) {
        Firmware[] ret = {};

        var list = get_list_for_platform (platform);
        if (list != null) {
            foreach (var firmware in list.list_firmware ())
                ret += firmware;
        }

        var adapters = platform.get_adapter_platforms ();
        foreach (var adapter in adapters) {
            var list2 = get_list_for_platform (adapter);
            if (list2 != null) {
                foreach (var firmware in list2.list_firmware ())
                    ret += firmware;
            }
        }

        return ret;
    }

    public async bool install_firmware (File file) throws Error {
        var bytes = yield file.load_bytes_async (null, null);

        var md5 = Checksum.compute_for_bytes (MD5, bytes);
        var sha512 = Checksum.compute_for_bytes (SHA512, bytes);

        var data_dir = Environment.get_user_data_dir ();
        var bios_path = Path.build_filename (data_dir, "highscore", "bios");
        var bios_dir = File.new_for_path (bios_path);

        if (!bios_dir.query_exists ())
            bios_dir.make_directory_with_parents ();

        bool did_install = false;
        bool did_reinstall = false;

        foreach (var f in all_firmware) {
            if (!f.matches (md5, sha512))
                continue;

            var dest = f.get_file ();

            try {
                f.check ();
                did_reinstall = true;
                yield dest.delete_async ();
            } catch (Error e) {}

            var stream = dest.create_readwrite (NONE);
            var output_stream = stream.get_output_stream ();
            output_stream.write_bytes (bytes);
            stream.close ();

            f.changed ();

            did_install = true;
        }

        if (!did_install)
            throw new FirmwareError.MISSING (_("Not a firmware"));

        return did_reinstall;
    }
}
