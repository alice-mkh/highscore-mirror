// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.WonderSwan.Metadata : Object, GameMetadata {
    public bool vertical { get; set; }

    public Metadata (bool vertical) {
        Object (vertical: vertical);
    }

    public Metadata.empty () {}

    public override int get_version () {
        return 2;
    }

    protected VariantType serialize_type () {
        return VariantType.BOOLEAN;
    }

    protected Variant serialize () {
        return vertical;
    }

    protected void deserialize (Variant variant) {
        vertical = variant.get_boolean ();
    }
}
