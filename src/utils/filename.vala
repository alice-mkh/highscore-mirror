// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Filename {
    private Regex filename_ext_regex = null;

    public string get_title (string name) {
        string filtered_name;

        try {
            if (filename_ext_regex == null)
                filename_ext_regex = /\.\w+$/;

            filtered_name = filename_ext_regex.replace (name, name.length, 0, "");
        } catch (RegexError e) {
            error ("Regex replacement failed: %s", e.message);
        }

        filtered_name = filtered_name.split ("(")[0];
        filtered_name = filtered_name.strip ();

        return filtered_name;
    }
}
