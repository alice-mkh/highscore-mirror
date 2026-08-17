// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.FirmwareManager : Object {
    private static FirmwareManager? instance;

    private Firmware[] all_firmware;
    private HashTable<Hs.Platform, FirmwareList?> platform_to_list;
    private HashTable<string, Firmware> firmware_by_nick;

    private FirmwareManager () {}

    construct {
        platform_to_list = new HashTable<Hs.Platform, FirmwareList?> (direct_hash, direct_equal);
        firmware_by_nick = new HashTable<string, Firmware> (str_hash, str_equal);
        all_firmware = {};

        var platforms = PlatformRegistry.get_instance ().get_all_platforms (
            INCLUDE_ADAPTERS | SORT_BY_ID
        );

        foreach (var platform in platforms) {
            var list = platform.create_firmware_list ();
            if (list == null)
                continue;

            if (list.platform in platform_to_list)
                list = platform_to_list[list.platform];

            platform_to_list[platform.platform] = list;

            if (list.platform == platform.platform) {
                var firmware = list.list_firmware ();

                foreach (var f in firmware) {
                    all_firmware += f;
                    firmware_by_nick[f.nick] = f;
                }
            }
        }
    }

    public static FirmwareManager? get_instance () {
        if (instance == null)
            instance = new FirmwareManager ();

        return instance;
    }

    public FirmwareList? list_firmware_for_platform (
        Platform platform,
        bool exclude_parents = false
    ) {
        if (!(platform.platform in platform_to_list))
            return null;

        var list = platform_to_list[platform.platform];

        if (exclude_parents && list.platform != platform.platform)
            return null;

        return list;
    }

    public Firmware[] list_firmware_for_platform_and_adapters (Platform platform) {
        Firmware[] ret = {};

        var list = list_firmware_for_platform (platform);
        if (list != null) {
            foreach (var firmware in list.list_firmware ())
                ret += firmware;
        }

        var adapters = platform.get_adapter_platforms ();
        foreach (var adapter in adapters) {
            var list2 = list_firmware_for_platform (adapter);

            if (list2 != null && list2.platform == adapter.platform) {
                foreach (var firmware in list2.list_firmware ())
                    ret += firmware;
            }
        }

        return ret;
    }

    public Firmware? find_firmware (string nick) {
        if (nick in firmware_by_nick)
            return firmware_by_nick[nick];

        return null;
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
