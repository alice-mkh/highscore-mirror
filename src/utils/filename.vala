// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Filename {
    private const string[] TITLES_WITH_NUMBERS = {
        "1869 - Erlebte",
        "1941 - Counter",
        "1943 - The Battle",
        "1943 - Battle",
        "1943 - One Year After",
        "1985 - The Day After",
        "1994 - Ten Years After",
        "1999 - Hore",
        "2010 - Street",
        "2010 - The Graphic",
        "2010 - Graphic",
    };

    private Regex number_regex = null;

    public string get_title (string name) {
        string filtered_name;

        if (number_regex == null) {
            try {
                // "1234 - " at the beginning of the string
                number_regex = new Regex ("^\\d{4} - ");
            } catch (RegexError e) {
                error ("Invalid regex: %s", e.message);
            }
        }

        FileUtils.split_filename (name, out filtered_name, null);

        if (number_regex.match (filtered_name)) {
            bool trim_number = true;

            foreach (var str in TITLES_WITH_NUMBERS) {
                if (filtered_name.has_prefix (str)) {
                    trim_number = false;
                    break;
                }
            }

            if (trim_number)
                filtered_name = filtered_name.substring (7);
        }

        filtered_name = filtered_name.split ("(")[0];
        filtered_name = filtered_name.split ("[")[0];
        filtered_name = filtered_name.strip ();

        return filtered_name;
    }
}
