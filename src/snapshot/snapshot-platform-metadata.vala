// This file is part of Highscore. License: GPL-3.0-or-later

public class SnapshotPlatformMetadata {
    private HashTable<Key?, string?> data;

    public SnapshotPlatformMetadata () {
        data = new HashTable<Key?, string?> (Key.hash, Key.equal);
    }

    public void @set (string platform, string name, string value) {
        Key key = { platform, name };

        data[key] = value;
    }

    internal List<unowned Key?> get_keys () {
        return data.get_keys ();
    }

    public string? @get (string platform, string name) {
        Key key = { platform, name };

        return data[key];
    }

    public void load (KeyFile keyfile) throws Error {
        var groups = keyfile.get_groups ();

        foreach (var group in groups) {
            if (group == "Metadata" || group == "Screenshot")
                continue;

            var keys = keyfile.get_keys (group);

            foreach (var key in keys) {
                var value = keyfile.get_string (group, key);

                @set (group, key, value);
            }
        }
    }

    public void write (KeyFile keyfile) throws Error {
        foreach (var key in get_keys ()) {
            var platform = key.platform;
            var name = key.name;
            var value = @get (platform, name);

            keyfile.set_string (platform, name, value);
        }
    }

    internal struct Key {
        string platform;
        string name;

        public static uint hash (Key? key) {
            return str_hash (@"$(key.platform)/$(key.name)");
        }

        public static bool equal (Key? a, Key? b) {
            return a.platform == b.platform && a.name == b.name;
        }
    }
}
