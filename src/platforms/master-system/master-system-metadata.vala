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
        var accessories = Databases.get_accessories (id);

        if (Databases.SupportedAccessories.NONE in accessories)
            return NONE;

        if (Databases.SupportedAccessories.LIGHT_PHASER in accessories)
            return LIGHT_PHASER;

        if (Databases.SupportedAccessories.PADDLE in accessories)
            return PADDLE;

        return NONE;
    }

    public Databases.FMAudioSupport get_fm_audio_support () {
        return Databases.get_fm_audio_support (id);
    }
}
