// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.CoreRegistry : Object {
    public struct SuggestedCore {
        string name;
        string id;
        string extension;
    }

    private static CoreRegistry instance;
    private HashTable<string, Hs.CoreDescriptor> cores;
    private HashTable<Hs.Platform, SuggestedCore?> suggested_cores;

    private CoreRegistry () {
        cores = new HashTable<string, Hs.CoreDescriptor> (str_hash, str_equal);
        suggested_cores = new HashTable<Hs.Platform, SuggestedCore?> (direct_hash, direct_equal);

        try {
            scan_directory (File.new_for_path (Config.CORES_DIR));
        } catch (Error e) {
            critical ("Failed to scan cores: %s", e.message);
        }

        parse_suggested_cores ();
    }

    private void scan_directory (File directory) throws Error {
        if (NO_CORES in Debug.get_flags ())
            return;

        if (!directory.query_exists ())
            return;

        var enumerator = directory.enumerate_children (
            FileAttribute.STANDARD_NAME + "," + FileAttribute.STANDARD_TYPE, 0
        );

        FileInfo info;
        while ((info = enumerator.next_file ()) != null) {
            var name = info.get_name ();
            var child_file = directory.get_child (name);

            if (info.get_file_type () == DIRECTORY) {
                scan_directory (child_file);
                continue;
            }

            if (!name.has_suffix (".highscore"))
                continue;

            try {
                var core = new Hs.CoreDescriptor (child_file);
                core.parse ();

                if (unlikely (core.id in cores)) {
                    debug ("Duplicate core: %s", core.id);
                    continue;
                }

                cores[core.id] = core;
            } catch (Error e) {
                critical ("Error when parsing %s: %s", name, e.message);
            }
        }
    }

    public static CoreRegistry get_instance () {
        if (unlikely (instance == null))
            instance = new CoreRegistry ();

        return instance;
    }

    public Hs.CoreDescriptor[] get_cores () {
        var values = cores.get_values ();
        var result = new Gee.ArrayList<Hs.CoreDescriptor> ();

        foreach (var core in values)
            result.add (core);

        result.sort (compare_cores);

        return result.to_array ();
    }

    public Hs.CoreDescriptor get_core (string filename) {
        return cores[filename];
    }

    public Hs.CoreDescriptor[] find_cores_for_platform (Platform platform) {
        var values = cores.get_values ();
        var result = new Gee.ArrayList<Hs.CoreDescriptor> ();

        foreach (var core in values) {
            var platforms = core.get_platforms ();

            if (platform.platform in platforms)
                result.add (core);
        }

        result.sort (compare_cores);

        return result.to_array ();
    }

    public Hs.CoreDescriptor[] find_cores_for_platform_or_adapters (Platform platform) {
        var values = cores.get_values ();
        var result = new Gee.ArrayList<Hs.CoreDescriptor> ();

        var adapters = platform.get_adapter_platforms ();

        foreach (var core in values) {
            var platforms = core.get_platforms ();

            if (platform.platform in platforms)
                result.add (core);

            foreach (var adapter in adapters) {
                if (adapter == platform)
                    continue;

                if (adapter.platform in platforms)
                    result.add (core);
            }
        }

        result.sort (compare_cores);

        return result.to_array ();
    }

    public Hs.CoreDescriptor? get_core_for_platform (Platform platform) {
        var preferred_core = get_preferred_core (platform);

        if (preferred_core == null) {
            var cores = find_cores_for_platform (platform);

            if (cores.length > 0)
                return cores[0];

            return null;
        }

        return preferred_core;
    }

    public Hs.CoreDescriptor? get_preferred_core (Platform platform) {
        var settings = new Settings.with_path (
            "app.drey.Highscore.platform",
            @"/app/drey/Highscore/platform/$(platform.id)/"
        );

        var preferred_core = settings.get_string ("preferred-core");

        if (preferred_core in cores &&
            platform.platform in cores[preferred_core].get_platforms ()) {
            return cores[preferred_core];
        }

        return null;
    }

    public void set_preferred_core (Platform platform, Hs.CoreDescriptor? core) {
        var settings = new Settings.with_path (
            "app.drey.Highscore.platform",
            @"/app/drey/Highscore/platform/$(platform.id)/"
        );

        if (core == null)
            settings.reset ("preferred-core");
        else
            settings.set_string ("preferred-core", core.id);
    }

    public SuggestedCore[] get_suggested_cores () {
        var found = new HashTable<string, SuggestedCore?> (str_hash, str_equal);

        foreach (var platform in suggested_cores.get_keys ()) {
            var suggested = suggested_cores[platform];

            if (suggested.id in cores)
                continue;

            found[suggested.id] = suggested;
        }

        var values = found.get_values ();
        values.sort ((a, b) => {
            return a.name.collate (b.name);
        });

        SuggestedCore[] ret = {};

        foreach (var suggested in values)
            ret += suggested;

        return ret;
    }

    public SuggestedCore? get_suggested_core (Platform platform) {
        if (platform.platform in suggested_cores)
            return suggested_cores[platform.platform];

        return null;
    }

    private void parse_suggested_cores () {
        var keyfile_file = File.new_build_filename (Config.DATA_DIR, "suggested-cores");
        if (!keyfile_file.query_exists ())
            return;

        try {
            var keyfile = new KeyFile ();
            keyfile.load_from_file (keyfile_file.peek_path (), NONE);

            foreach (var group in keyfile.get_groups ()) {
                var platform = Hs.Platform.get_from_name (group);
                if (unlikely (platform == UNKNOWN)) {
                    warning ("Unknown platform in suggested cores: %s", group);
                    continue;
                }

                var name = keyfile.get_string (group, "Name");
                var id = keyfile.get_string (group, "ID");
                var extension = keyfile.get_string (group, "Extension");

                SuggestedCore core = { name, id, extension };

                suggested_cores[platform] = core;
            }
        } catch (Error e) {
            critical ("Failed to parse suggested cores: %s", e.message);
            suggested_cores.remove_all ();
        }
    }

    private static int compare_cores (Hs.CoreDescriptor a, Hs.CoreDescriptor b) {
        return strcmp (a.id.ascii_down (), b.id.ascii_down ());
    }
}
