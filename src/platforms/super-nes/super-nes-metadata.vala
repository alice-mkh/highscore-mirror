// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.SuperNes.Metadata : Object, GameMetadata {
    public string title { get; set; }

    public Metadata (string title) {
        Object (title: title);
    }

    public Metadata.empty () {}

    protected VariantType serialize_type () {
        return VariantType.STRING;
    }

    protected Variant serialize () {
        return title;
    }

    protected void deserialize (Variant variant) {
        title = variant.get_string ();
    }

    public override int get_version () {
        return 1;
    }
}
