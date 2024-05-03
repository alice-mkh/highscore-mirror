// This file is part of Highscore. License: GPL-3.0+.

public errordomain Highscore.FirmwareError {
    MISSING,
    WRONG_MD5,
    WRONG_SHA512
}

public class Highscore.Firmware : Object {
    public string id { get; construct; }
    public string name { get; construct; }

    public string filename { get; set; }
    public string? md5 { get; set; }
    public string? sha512 { get; set; }

    public signal void changed ();

    public Firmware (string id, string name) {
        Object (id: id, name: name);
    }

    public File get_file () {
        var data_dir = Environment.get_user_data_dir ();
        var bios_path = Path.build_filename (data_dir, "highscore", "bios");
        var bios_dir = File.new_for_path (bios_path);

        return bios_dir.get_child (filename);
    }

    public void check () throws Error {
        var file = get_file ();

        if (!file.query_exists ())
            throw new FirmwareError.MISSING ("Firmware is missing");

        var bytes = file.load_bytes (null, null);

        var md5 = Checksum.compute_for_bytes (MD5, bytes);

        if (md5 != this.md5)
            throw new FirmwareError.WRONG_MD5 ("Wrong MD5 sum");

        var sha512 = Checksum.compute_for_bytes (SHA512, bytes);

        if (sha512 != this.sha512)
            throw new FirmwareError.WRONG_SHA512 ("Wrong SHA-512 sum");
   }
}
