// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MasterSystem.Metadata : Object, GameMetadata {
    public uint64 id { get; set; }

    public Metadata (uint64 id) {
        Object (id: id);
    }

    public Metadata.empty () {}

    protected VariantType serialize_type () {
        return VariantType.UINT64;
    }

    protected Variant serialize () {
        return id;
    }

    protected void deserialize (Variant variant) {
        id = variant.get_uint64 ();
    }

    public bool supports_light_phaser () {
        var db = new GameDatabase ("master-system-controllers");

        var id_str = "%016llX".printf (id);
        if (!db.has_record (id_str))
            return false;

        var controller_str = db.get_string (id_str);

        return controller_str == "phaser";
    }
}
