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
        OPTIONAL,
    }

    public uint id { get; construct; }
    public string nick { get; construct; }
    public string name { get; construct; }
    public string filename { get; construct; }
    public FirmwareFlags flags { get; construct; }

    private Version[] versions;

    public signal void changed ();

    public Firmware (
        uint id,
        string nick,
        string name,
        string filename,
        FirmwareFlags flags = NONE
    ) {
        Object (id: id, nick: nick, name: name, filename: filename, flags: flags);

        versions = {};
    }

    public File get_file () {
        var data_dir = Environment.get_user_data_dir ();
        var bios_path = Path.build_filename (data_dir, "highscore", "bios");
        var bios_dir = File.new_for_path (bios_path);

        return bios_dir.get_child (filename);
    }

    public string? get_current_md5 () {
        var file = get_file ();

        if (!file.query_exists ())
            return null;

        Bytes bytes;
        try {
            bytes = file.load_bytes (null, null);
        } catch (Error e) {
            critical ("Failed to get md5: %s", e.message);
            return null;
        }

        return Checksum.compute_for_bytes (MD5, bytes);
    }

    public string? get_current_sha512 () {
        var file = get_file ();

        if (!file.query_exists ())
            return null;

        Bytes bytes;
        try {
            bytes = file.load_bytes (null, null);
        } catch (Error e) {
            critical ("Failed to get sha512: %s", e.message);
            return null;
        }

        return Checksum.compute_for_bytes (SHA512, bytes);
    }

    public string? get_version () {
        var file = get_file ();

        if (!file.query_exists ())
            return null;

        Bytes bytes;
        try {
            bytes = file.load_bytes (null, null);
        } catch (Error e) {
            critical ("Failed to get version: %s", e.message);
            return null;
        }

        var md5 = Checksum.compute_for_bytes (MD5, bytes);
        var sha512 = Checksum.compute_for_bytes (SHA512, bytes);

        for (int i = 0; i < versions.length; i++) {
            var version = versions[i];

            if (md5 == version.md5 && sha512 == version.sha512)
                return version.id;
        }

        return null;
    }

    public void add_version (string id, string md5, string sha512) {
        Version version = { id, md5, sha512 };

        versions += version;
    }

    public bool has_multiple_versions () {
        return versions.length > 1;
    }

    public void check () throws Error {
        var file = get_file ();

        if (!file.query_exists ())
            throw new FirmwareError.MISSING ("Firmware is missing");

        var bytes = file.load_bytes (null, null);
        var md5 = Checksum.compute_for_bytes (MD5, bytes);
        var sha512 = Checksum.compute_for_bytes (SHA512, bytes);

        foreach (var version in versions) {
            try {
                version.check (md5, sha512);
                return;
            } catch (FirmwareError e) {
                continue;
            }
        }

        throw new FirmwareError.WRONG_SHA512 ("Wrong checksum");
    }

    public string get_md5sum () throws Error {
        var file = get_file ();

        if (!file.query_exists ())
            throw new FirmwareError.MISSING ("Firmware is missing");

        var bytes = file.load_bytes (null, null);
        return Checksum.compute_for_bytes (MD5, bytes);
    }

    public string get_sha512sum () throws Error {
        var file = get_file ();

        if (!file.query_exists ())
            throw new FirmwareError.MISSING ("Firmware is missing");

        var bytes = file.load_bytes (null, null);
        return Checksum.compute_for_bytes (SHA512, bytes);
    }

    public bool matches (string? md5, string? sha512) {
        assert (md5 != null || sha512 != null);

        foreach (var version in versions) {
            bool md5_matches = md5 == null || version.md5 == md5;
            bool sha512_matches = sha512 == null || version.sha512 == sha512;

            if (md5_matches && sha512_matches)
                return true;
        }

        return false;
    }
}
