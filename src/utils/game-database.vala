// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GameDatabase : Object {
    public string name { get; construct; }

    private Json.Object data;

    public GameDatabase (string name) {
        Object (name: name);
    }

    construct {
        var db_path = Path.build_filename (
            Config.DATA_DIR, "databases", @"$name.json", null
        );

        var parser = new Json.Parser ();

        try {
            parser.load_from_mapped_file (db_path);
        } catch (Error e) {
            error ("Failed to load the %s database: %s", name, e.message);
        }

        var root = parser.get_root ();

        if (unlikely (!(root.get_value_type () == typeof (Json.Object))))
            error ("%s database is not an object", name);

        data = root.get_object ();
    }

    public bool has_record (string key) {
        return data.has_member (key);
    }

    public string get_string (string key) {
        return data.get_string_member (key);
    }

    public int get_int (string key) {
        return (int) data.get_int_member (key);
    }

    public string[] get_string_array (string key) {
        var array = data.get_array_member (key);
        string[] ret = {};

        for (uint i = 0; i < array.get_length (); i++)
            ret += array.get_string_element (i);

        return ret;
    }

    public string get_array_string_element (string key, uint index) {
        var array = data.get_array_member (key);

        return array.get_string_element (index);
    }

    public int get_array_int_element (string key, uint index) {
        var array = data.get_array_member (key);

        return (int) array.get_int_element (index);
    }
}
