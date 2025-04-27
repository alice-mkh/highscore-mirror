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

    public Hs.MasterSystemAccessory get_accessory () {
        var db = new GameDatabase ("master-system-controllers");

        var id_str = "%016llX".printf (id);
        if (!db.has_record (id_str))
            return NONE;

        var controller_str = db.get_string (id_str);

        if (controller_str == "phaser")
            return LIGHT_PHASER;

        if (controller_str == "paddle")
            return PADDLE;

        assert_not_reached ();
    }
}
