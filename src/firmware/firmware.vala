// This file is part of Highscore. License: GPL-3.0-or-later

public errordomain Highscore.FirmwareError {
    MISSING,
    WRONG_MD5,
    WRONG_SHA512
}

public class Highscore.Firmware : Object {
    public struct Version {
        string id;
        string md5;
        string sha512;

        public void check (string md5, string sha512) throws FirmwareError {
            if (md5 != this.md5)
                throw new FirmwareError.WRONG_MD5 ("Wrong MD5 sum");

            if (sha512 != this.sha512)
                throw new FirmwareError.WRONG_SHA512 ("Wrong SHA-512 sum");
        }
    }

    [Flags]
    public enum FirmwareFlags {
        NONE = 0,
        UNIMPORTANT,
    }

    public uint id { get; construct; }
    public string nick { get; construct; }
    public string name { get; construct; }
    public string filename { get; construct; }
    public FirmwareFlags flags { get; construct; }

    public Hs.Platform platform { get; set; }

    private Version[] versions;

    public signal void changed ();

    private int current_version;
    private string? current_md5;
    private string? current_sha512;

    public Firmware (
        uint id,
        string nick,
        string name,
        string filename,
        FirmwareFlags flags = NONE
    ) {
        Object (id: id, nick: nick, name: name, filename: filename, flags: flags);
    }

    construct {
        versions = {};
        current_version = -1;

        changed.connect (changed_cb);
    }

    private void changed_cb () {
        current_md5 = current_sha512 = null;
        current_version = -1;
    }

    public File get_file () {
        var data_dir = Environment.get_user_data_dir ();
        var bios_path = Path.build_filename (data_dir, "highscore", "bios");
        var bios_dir = File.new_for_path (bios_path);

        return bios_dir.get_child (filename);
    }

    private void ensure_current_checksums () {
        if (current_md5 != null && current_sha512 != null)
            return;

        var file = get_file ();
        Bytes bytes;

        if (!file.query_exists ()) {
            current_md5 = current_sha512 = null;
            return;
        }

        try {
            bytes = file.load_bytes (null, null);
        } catch (Error e) {
            critical ("Failed to get version: %s", e.message);
            current_md5 = current_sha512 = null;
            return;
        }

        current_md5 = Checksum.compute_for_bytes (MD5, bytes);
        current_sha512 = Checksum.compute_for_bytes (SHA512, bytes);
    }

    private void ensure_current_version () {
        ensure_current_checksums ();

        if (current_md5 == null || current_sha512 == null) {
            current_version = -1;
            return;
        }

        for (int i = 0; i < versions.length; i++) {
            var version = versions[i];

            if (current_md5 == version.md5 && current_sha512 == version.sha512) {
                current_version = i;
                return;
            }
        }

        current_version = -1;
    }

    public string? get_current_md5 () {
        ensure_current_checksums ();

        return current_md5;
    }

    public string? get_current_sha512 () {
        ensure_current_checksums ();

        return current_sha512;
    }

    public string? get_current_version () {
        ensure_current_version ();

        if (current_version < 0)
            return null;

        return versions[current_version].id;
    }

    public string? find_version (string md5, string sha512) {
        foreach (var version in versions) {
            if (md5 == version.md5 && sha512 == version.sha512)
                return version.id;
        }

        return null;
    }

    public void add_version (string id, string md5, string sha512) {
        Version version = { id, md5, sha512 };

        versions += version;
    }

    public void check () throws Error {
        ensure_current_version ();

        if (current_md5 == null || current_sha512 == null)
            throw new FirmwareError.MISSING ("Firmware is missing");

        if (current_version < 0)
            throw new FirmwareError.WRONG_SHA512 ("Wrong checksum");
    }

    public bool matches (string md5, string sha512) {
        for (int i = 0; i < versions.length; i++) {
            var version = versions[i];

            if (md5 == version.md5 && sha512 == version.sha512)
                return true;
        }

        return false;
    }

    public bool matches_md5 (string md5) {
        for (int i = 0; i < versions.length; i++) {
            var version = versions[i];

            if (md5 == version.md5)
                return true;
        }

        return false;
    }

    public Hs.FirmwareRequirement get_requirement () {
        bool is_used = false;

        var cores = CoreRegistry.get_instance ().get_cores ();
        foreach (var core in cores) {
            var requirement = core.get_firmware_requirement (platform, id);

            if (requirement == REQUIRED)
                return REQUIRED;

            if (requirement != UNUSED)
                is_used = true;
        }

        if (is_used)
            return OPTIONAL;

        return UNUSED;
    }
}
