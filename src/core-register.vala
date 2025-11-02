// This file is part of Highscore. License: GPL-3.0-or-later

public errordomain Highscore.CoreError {
    INVALID_CORE_DESCRIPTOR,
    INVALID_FILE,
    MISSING_LICENSE,
}

public class Highscore.Core : Object {
    public Hs.CoreDescriptor descriptor { get; private set; }
    public string id { get; private set; }
    public string name { get; private set; }
    public string version { get; private set; }
    public string? commit { get; private set; }
    public string[] authors { get; private set; }
    public string[] copyright { get; private set; }
    public Gtk.License license { get; private set; }
    public string? license_text { get; private set; }
    public int state_version { get; private set; }

    public Core (File file) throws CoreError {
        assert (Module.supported ());

        descriptor = new Hs.CoreDescriptor (file);

        try {
            descriptor.parse ();
        } catch (Error e) {
            throw new CoreError.INVALID_CORE_DESCRIPTOR ("Invalid core descriptor: %s", e.message);
        }

        id = descriptor.id;
        name = descriptor.name;
        version = descriptor.version;
        commit = descriptor.commit;
        authors = descriptor.authors;
        copyright = descriptor.copyright;
        state_version = (int) descriptor.state_version;

        if (descriptor.license != null)
            license = LicenseUtils.spdx_to_license (descriptor.license);
        else
            license = CUSTOM;

        if (descriptor.license_path != null) {
            try {
                license_text = read_license (descriptor.license_path).strip ();
            } catch (Error e) {
                throw new CoreError.INVALID_FILE (
                    "Failed to read license: %s", e.message
                );
            }
        }

        debug ("Found core '%s' at %s", id, file.peek_path ());
    }

    private string read_license (string path) throws Error {
        var dir = descriptor.file.get_parent ();
        var license_file = File.new_build_filename (dir.peek_path (), path);

        uint8[] contents;
        license_file.load_contents (null, out contents, null);

        return (string) contents;
    }

    public Hs.Platform[] get_platforms () {
        return descriptor.get_platforms ();
    }

    public static int compare (Core a, Core b) {
        return strcmp (a.id.ascii_down (), b.id.ascii_down ());
    }
}

public class Highscore.CoreRegister : Object {
    public struct SuggestedCore {
        string name;
        string extension;
    }

    private static CoreRegister instance;
    private HashTable<string, Core> cores;
    private HashTable<string, SuggestedCore?> suggested_cores;

    private CoreRegister () {
        cores = new HashTable<string, Core> (str_hash, str_equal);
        suggested_cores = new HashTable<string, SuggestedCore?> (str_hash, str_equal);

        try {
            scan_directory (File.new_for_path (Config.CORES_DIR));
        } catch (Error e) {
            critical ("Failed to scan cores: %s", e.message);
        }

        parse_suggested_cores ();
    }

    private void scan_directory (File directory) throws Error {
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

            // Remove the ".highscore" suffix
            var id = name.substring (0, name.length - 10);

            try {
                if (id in cores) {
                    debug ("Duplicate core: %s", id);
                    continue;
                }

                cores[id] = new Core (child_file);
            } catch (Error e) {
                critical (
                    "Error when parsing '%s' descriptor: %s", id, e.message
                );
            }
        }
    }

    public static CoreRegister get_instance () {
        if (instance == null)
            instance = new CoreRegister ();

        return instance;
    }

    public Core[] get_cores () {
        var values = cores.get_values ();
        var result = new Gee.ArrayList<Core> ();

        foreach (var core in values)
            result.add (core);

        result.sort (Core.compare);

        return result.to_array ();
    }

    public Core get_core (string filename) {
        return cores[filename];
    }

    public Core[] find_cores_for_platform (Platform platform) {
        var values = cores.get_values ();
        var result = new Gee.ArrayList<Core> ();

        foreach (var core in values) {
            var platforms = core.get_platforms ();

            if (platform.platform in platforms)
                result.add (core);
        }

        result.sort (Core.compare);

        return result.to_array ();
    }

    public Core[] find_cores_for_platform_or_adapters (Platform platform) {
        var values = cores.get_values ();
        var result = new Gee.ArrayList<Core> ();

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

        result.sort (Core.compare);

        return result.to_array ();
    }

    public Core? get_core_for_platform (Platform platform) {
        var settings = new Settings.with_path (
            "app.drey.Highscore.platform",
            @"/app/drey/Highscore/platform/$(platform.id)/"
        );

        var preferred_core = settings.get_string ("preferred-core");

        if (preferred_core == "auto") {
            var cores = find_cores_for_platform (platform);

            if (cores.length > 0)
                return cores[0];

            return null;
        }

        return cores[preferred_core];
    }

    public SuggestedCore? get_suggested_core (Platform platform) {
        var name = platform.platform.get_name ();

        if (name in suggested_cores)
            return suggested_cores[name];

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
                if (platform == UNKNOWN) {
                    warning ("Unknown platform in suggested cores: %s", group);
                    continue;
                }

                var name = keyfile.get_string (group, "Name");
                var extension = keyfile.get_string (group, "Extension");

                SuggestedCore core = { name, extension };

                suggested_cores[group] = core;
            }
        } catch (Error e) {
            critical ("Failed to parse suggested cores: %s", e.message);
            suggested_cores.remove_all ();
        }
    }
}
