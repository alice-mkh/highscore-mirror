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
    private Regex article_regex = null;

    public string get_title (string name) {
        string filtered_name;

        if (number_regex == null) {
            try {
                // "1234 - " at the beginning of the string
                number_regex = new Regex ("^\\d{4} - ");
            } catch (RegexError e) {
                error ("Invalid regex: %s", e.message);
            }

            try {
                // ", The|An|A" with a word break afterwards
                article_regex = new Regex (", (The|An|A)\\b");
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

        try {
            MatchInfo article_info;

            if (article_regex.match_full (filtered_name, -1, 0, DEFAULT, out article_info)) {
                var article = article_info.fetch (1);
                int start, end;

                assert (article_info.fetch_pos (0, out start, out end));

                filtered_name = filtered_name.splice (start, end);
                filtered_name = @"$article $filtered_name";
            }
        } catch (RegexError e) {
            critical ("Failed to replace articles in '%s': %s", filtered_name, e.message);
        }

        return filtered_name;
    }

    // Keep in sync with search provider
    public int compare_titles (string a, string b) {
        unowned string aa, bb;

        if (a.has_prefix ("The "))
            aa = a.offset (4);
        else if (a.has_prefix ("An "))
            aa = a.offset (3);
        else if (a.has_prefix ("A "))
            aa = a.offset (2);
        else
            aa = a;

        if (b.has_prefix ("The "))
            bb = b.offset (4);
        else if (b.has_prefix ("An "))
            bb = b.offset (3);
        else if (b.has_prefix ("A "))
            bb = b.offset (2);
        else
            bb = b;

        return aa.collate (bb);
    }
}
