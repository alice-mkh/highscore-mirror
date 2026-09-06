// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.NeoGeoPocket.Metadata : Object, GameMetadata {
    public Metadata () {}

    public Metadata.empty () {}

    public override int get_version () {
        return 2;
    }

    protected VariantType serialize_type () {
        return new VariantType.tuple ({});
    }

    protected Variant serialize () {
        return new Variant.tuple ({});
    }

    protected void deserialize (Variant variant) {
    }
}
