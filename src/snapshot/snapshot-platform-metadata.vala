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
