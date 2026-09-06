// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.Nes.Metadata : Object, GameMetadata {
    public System system { get; set; }
    public Accessory accessory { get; set; }

    public Metadata (System system, Accessory accessory) {
        Object (system: system, accessory: accessory);
    }

    public Metadata.empty () {}

    protected VariantType serialize_type () {
        return new VariantType.tuple ({
            VariantType.STRING,
            VariantType.STRING,
        });
    }

    protected Variant serialize () {
        return new Variant.tuple ({
            system.to_string (),
            accessory.to_string (),
        });
    }

    protected void deserialize (Variant variant) {
        var system_str = variant.get_child_value (0).get_string ();
        var accessory_str = variant.get_child_value (1).get_string ();

        system = System.from_string (system_str) ?? System.ANY;
        accessory = Accessory.from_string (accessory_str) ?? Accessory.NONE;
    }

    public override int get_version () {
        return 2;
    }
}
