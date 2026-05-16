// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Filename {
    public string get_title (string name) {
        string filtered_name;

        FileUtils.split_filename (name, out filtered_name, null);

        filtered_name = filtered_name.split ("(")[0];
        filtered_name = filtered_name.strip ();

        return filtered_name;
    }
}
