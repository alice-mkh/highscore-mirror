// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.FileUtils {
    private const string HOST_PATH_ATTR = "xattr::document-portal.host-path";

    internal File get_directory_safely (File parent, string initial_name, bool allow_existing) {
        int i = 0;

        while (true) {
            string name;

            if (i == 0)
                name = initial_name;
            else
                name = @"$initial_name ($i)";

            var child = parent.get_child (name);

            if (!child.query_exists ())
                return child;

            if (allow_existing && child.query_file_type (NONE) == DIRECTORY)
                return child;

            i++;
        }
    }

    internal File try_get_host_file (File file) throws Error {
        var info = file.query_info (
            HOST_PATH_ATTR,
            NONE
        );

        if (!info.has_attribute (HOST_PATH_ATTR))
            return file;

        var path = info.get_attribute_string (HOST_PATH_ATTR);

        var host_file = File.new_for_path (path);
        if (!host_file.query_exists ())
            return file;

        return host_file;
    }

    internal void split_filename (string name, out string basename, out string extension) {
        var pos = name.last_index_of_char ('.');

        if (pos < 0) {
            basename = name;
            extension = "";
            return;
        }

        basename = name.substring (0, pos);
        extension = name.substring (pos + 1);
    }

    internal File replace_extension (File file, string new_extension) {
        string basename;

        split_filename (file.get_basename (), out basename, null);

        var parent = file.get_parent ();

        return parent.get_child (@"$basename.$new_extension");
    }

    internal File get_file_with_unique_name (File parent, string initial_name) {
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

    internal async void copy_recursively (File src, File dest) throws Error {
        var src_type = src.query_file_type (NONE);

        if (src_type == DIRECTORY) {
            if (!dest.query_exists ())
                dest.make_directory_with_parents ();

            var enumerator = yield src.enumerate_children_async (
                FileAttribute.STANDARD_NAME, NONE
            );

            for (var info = enumerator.next_file (); info != null; info = enumerator.next_file ()) {
                var child_name = info.get_name ();
                var src_child = src.get_child (child_name);
                var dest_child = dest.get_child (child_name);

                yield copy_recursively (src_child, dest_child);
            }
        } else {
            yield src.copy_async (dest, NONE);
        }
    }

    internal async void delete_recursively (File file) throws Error {
        var src_type = file.query_file_type (NONE);

        if (src_type == DIRECTORY) {
            var enumerator = yield file.enumerate_children_async (
                FileAttribute.STANDARD_NAME, NONE
            );

            for (var info = enumerator.next_file (); info != null; info = enumerator.next_file ()) {
                var child_name = info.get_name ();
                var child = file.get_child (child_name);

                yield delete_recursively (child);
            }
        }

        yield file.delete_async ();
    }

    internal void delete_recursively_sync (File file) throws Error {
        var src_type = file.query_file_type (NONE);

        if (src_type == DIRECTORY) {
            var enumerator = file.enumerate_children (
                FileAttribute.STANDARD_NAME, NONE
            );

            for (var info = enumerator.next_file (); info != null; info = enumerator.next_file ()) {
                var child_name = info.get_name ();
                var child = file.get_child (child_name);

                delete_recursively_sync (child);
            }
        }

        file.delete ();
    }

    internal async File? find_common_parent (File[] files, File limit) throws Error {
        File? candidate = null;

        foreach (var file in files) {
            var parent = file.get_parent ();

            if (candidate == null)
                candidate = parent;

            // Files are scattered across different dirs. We are missing the
            // case like: dir1 [ dir2 [ file1 file2 ] file3 ], but oh well
            if (candidate != null && !candidate.equal (parent))
                return null;
        }

        if (candidate == null)
            return null;

        // Check if the directory is empty except for our files
        var enumerator = yield candidate.enumerate_children_async (
            FileAttribute.STANDARD_NAME, NONE
        );

        for (var info = enumerator.next_file (); info != null; info = enumerator.next_file ()) {
            var child_name = info.get_name ();
            var child = candidate.get_child (child_name);

            bool can_delete = false;

            foreach (var c in files) {
                if (child.equal (c)) {
                    can_delete = true;
                    break;
                }
            }

            if (!can_delete) {
                // It's not empty, so not a parent
                return null;
            }
        }

        // Check if this parent is inside another dir with only that file and
        // nothing else, recursively
        while (true) {
            var parent = candidate.get_parent ();
            if (parent == null || parent == limit)
                break;

            enumerator = yield parent.enumerate_children_async (
                FileAttribute.STANDARD_NAME, NONE
            );

            bool is_empty_otherwise = true;

            for (var info = enumerator.next_file (); info != null; info = enumerator.next_file ()) {
                var child_name = info.get_name ();
                var child = parent.get_child (child_name);

                if (!child.equal (candidate)) {
                    is_empty_otherwise = false;
                    break;
                }
            }

            if (!is_empty_otherwise)
                break;

            candidate = parent;
        }

        return candidate;
    }
}
