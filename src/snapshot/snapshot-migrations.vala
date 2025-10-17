// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.SnapshotMigrations {
    private int VERSION = 1;

    private async int read_version (File save_dir) throws Error {
        if (!save_dir.query_exists ())
            return VERSION;

        var version_file = save_dir.get_child (".version");
        if (!version_file.query_exists ())
            return 0;

        uint8[] contents;
        yield version_file.load_contents_async (null, out contents, null);

        var str = (string) contents;
        str = str.strip ();

        return int.parse (str);
    }

    private async void write_version (File save_dir) throws Error {
        if (!save_dir.query_exists ())
            save_dir.make_directory_with_parents ();

        var version_file = save_dir.get_child (".version");
        var version_str = @"$VERSION\n";

        yield version_file.replace_contents_async (
            version_str.data, null, false, NONE, null, null
        );
    }

    public async void migrate (File save_dir) throws Error {
        int version = yield read_version (save_dir);
        if (version >= VERSION)
            return;

        message ("Updating snapshots from version %d to %d", version, VERSION);

        yield write_version (save_dir);
    }
}
