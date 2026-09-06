// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.VideoFilterRegistry : Object {
    private static VideoFilterRegistry instance;
    private HashTable<string, VideoFilterDescription> filters;

    private VideoFilterRegistry () {
        filters = new HashTable<string, VideoFilterDescription> (str_hash, str_equal);

        try {
            var system_dir = File.new_build_filename (
                Config.DATA_DIR, "filters"
            );
            var user_dir = File.new_build_filename (
                Environment.get_user_data_dir (), "highscore", "filters"
            );

            assert (system_dir.query_exists ());

            try {
                user_dir.make_directory_with_parents ();
            } catch (IOError.EXISTS e) {
            }

            enumerate_dir (system_dir, false);
            enumerate_dir (user_dir, true);
        } catch (Error e) {
            critical ("%s", e.message);
        }

        assert (get_filter ("nearest") != null);
        assert (get_filter ("aann")    != null);
        assert (get_filter ("bicubic") != null);
        assert (get_filter ("xbrz")    != null);
    }

    private void enumerate_dir (File dir, bool user) throws Error {
        var enumerator = dir.enumerate_children (
            FileAttribute.STANDARD_NAME + "," + FileAttribute.STANDARD_TYPE, 0
        );

        FileInfo info;
        while ((info = enumerator.next_file ()) != null) {
            var name = info.get_name ();

            if (info.get_file_type () == DIRECTORY) {
                enumerate_dir (dir.get_child (name), user);

                continue;
            }

            if (!name.has_suffix (".filter"))
                continue;

            var file = dir.get_child (name);

            // Remove the ".filter" suffix
            name = name.substring (0, name.length - 7);

            if (user)
                name = @"user:$name";

            if (unlikely (name in filters)) {
                critical ("Duplicate filter: %s", name);
                continue;
            }

            try {
                filters[name] = new VideoFilterDescription (file, name);
            } catch (Error e) {
                critical (
                    "Error when parsing '%s' filter: %s", name, e.message
                );
            }
        }
    }

    public static VideoFilterRegistry get_instance () {
        if (unlikely (instance == null))
            instance = new VideoFilterRegistry ();

        return instance;
    }

    public VideoFilterDescription? get_filter (string name) {
        return filters[name];
    }

    public VideoFilterDescription[] get_internal_filters () {
        var values = filters.get_values ();
        var result = new Gee.ArrayList<VideoFilterDescription> ();

        foreach (var filter in values) {
            if (filter.is_internal)
                result.add (filter);
        }

        result.sort (VideoFilterDescription.compare);

        return result.to_array ();
    }

    public VideoFilterDescription[] get_unique_internal_filters () {
        var all_filters = get_internal_filters ();
        var result = new Gee.ArrayList<VideoFilterDescription> ();

        var names = new GenericSet<string> (str_hash, str_equal);

        foreach (var filter in all_filters) {
            var name = filter.internal_name;

            if (name != null) {
                if (name in names)
                    continue;

                names.add (name);
            }

            result.add (filter);
        }

        result.sort (VideoFilterDescription.compare_internal);

        return result.to_array ();
    }

    public VideoFilterDescription[] get_user_filters () {
        var values = filters.get_values ();
        var result = new Gee.ArrayList<VideoFilterDescription> ();

        foreach (var filter in values) {
            if (!filter.is_internal)
                result.add (filter);
        }

        result.sort (VideoFilterDescription.compare);

        return result.to_array ();
    }
}
