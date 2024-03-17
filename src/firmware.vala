// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Firmware : Object {
    public string id { get; construct; }
    public string name { get; construct; }

    public string filename { get; set; }
    public string? md5 { get; set; }
    public string? sha512 { get; set; }

    public Firmware (string id, string name) {
        Object (id: id, name: name);
    }

    public File get_file () {
        var data_dir = Environment.get_user_data_dir ();
        var bios_path = Path.build_filename (data_dir, "highscore", "bios");
        var bios_dir = File.new_for_path (bios_path);

        return bios_dir.get_child (filename);
    }
}
