// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WonderSwan.Metadata : Object, GameMetadata {
    public bool vertical { get; set; }

    public Metadata (bool vertical) {
        Object (vertical: vertical);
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
