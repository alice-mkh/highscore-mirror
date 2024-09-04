// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SegaSaturn.Metadata : Object, GameMetadata {
    public string product_number { get; set; }

    public Metadata (string product_number) {
        Object (product_number: product_number);
    }

    protected VariantType serialize_type () {
        return VariantType.STRING;
    }

    protected Variant serialize () {
        return product_number;
    }

    protected void deserialize (Variant variant) {
        product_number = variant.get_string ();
    }
}
