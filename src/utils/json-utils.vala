// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.JsonUtils {
    public Json.Node read_database (string name) {
        var db_path = Path.build_filename (
            Config.DATA_DIR, "databases", @"$name.json", null
        );

        var parser = new Json.Parser ();

        try {
            parser.load_from_mapped_file (db_path);
        } catch (Error e) {
            error ("Failed to load the %s database: %s", name, e.message);
        }

        return parser.get_root ();
    }
}
