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

    private const string[] ARTICLES = {
        // English
        "The", "An", "A",

        //  German
        "Der", "Die", "Das",

        // French, Italian, Spanish
        "Le", "Les", "La", "El", "Las", "Los", "Lo", "I", "Il", "Gli", "L'"
    };

    private Regex number_regex = null;
    private Regex article_regex = null;

    private inline void init_regexes () {
        try {
            // "1234 - " at the beginning of the string
            number_regex = new Regex ("^\\d{4} - ");
        } catch (RegexError e) {
            error ("Invalid regex: %s", e.message);
        }

        try {
            // ", The|An|A|etc" with a word break afterwards
            string[] article_strings = {};

            foreach (var article in ARTICLES) {
                // Apostrophe isn't counted as part of a word, so instead
                // of e.g. "The\b", we instead do "L\b'"
                if (article.has_suffix ("'")) {
                    var without_apostrophe = article.substring (0, article.length - 1);
                    article_strings += @"$without_apostrophe\\b\\'";
                    continue;
                }

                article_strings += @"$article\\b";
            }

            var articles = string.joinv ("|", article_strings);

            article_regex = new Regex (@", ($articles)");
        } catch (RegexError e) {
            error ("Invalid regex: %s", e.message);
        }
    }

    public string get_title (string name) {
        string filtered_name;

        if (number_regex == null || article_regex == null)
            init_regexes ();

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

                if (article.has_suffix ("'"))
                    filtered_name = @"$article$filtered_name";
                else
                    filtered_name = @"$article $filtered_name";
            }
        } catch (RegexError e) {
            critical ("Failed to replace articles in '%s': %s", filtered_name, e.message);
        }

        return filtered_name;
    }

    // Keep in sync with search provider
    public int compare_titles (string a, string b) {
        unowned string aa = a, bb = b;
        bool found_a = false, found_b = false;

        foreach (var article in ARTICLES) {
            if (found_a && found_b)
                break;

            string article_with_space;

            if (article.has_suffix ("'"))
                article_with_space = article;
            else
                article_with_space = article + " ";

            if (!found_a && a.has_prefix (article_with_space)) {
                aa = a.offset (article_with_space.length);
                found_a = true;
            }

            if (!found_b && b.has_prefix (article_with_space)) {
                bb = b.offset (article_with_space.length);
                found_b = true;
            }
        }

        return aa.collate (bb);
    }
}
