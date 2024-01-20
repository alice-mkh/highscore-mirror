// This file is part of Highscore. License: GPL-3.0+.

namespace Highscore.FileUtils {
    public File get_directory_safely (File parent, string initial_name) {
        int i = 0;

        while (true) {
            string name;

            if (i == 0)
                name = initial_name;
            else
                name = @"$initial_name ($i)";

            var child = parent.get_child (name);

            if (!child.query_exists () ||
                child.query_file_type (NONE) == DIRECTORY) {
                return child;
            }

            i++;
        }
    }

    public void split_filename (string name, out string basename, out string extension) {
        var pos = name.last_index_of_char ('.');

        if (pos < 0) {
            basename = name;
            extension = "";
            return;
        }

        basename = name.substring (0, pos);
        extension = name.substring (pos + 1, -1);
    }

    public File get_file_with_unique_name (File parent, string initial_name) {
        string initial_basename = "", extension = "";
        int i = 0;

        while (true) {
            string name;

            if (i == 0)
                name = initial_name;
            else
                name = @"$initial_basename ($i).$extension";

            var child = parent.get_child (name);

            if (!child.query_exists ())
                return child;

            if (i == 0)
                split_filename (initial_name, out initial_basename, out extension);

            i++;
        }
    }
}
