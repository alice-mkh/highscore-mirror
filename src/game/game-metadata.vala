// This file is part of Highscore. License: GPL-3.0-or-later

internal interface Highscore.GameMetadata : Object {
    public abstract VariantType serialize_type ();

    public abstract Variant serialize ();

    public abstract void deserialize (Variant variant);

    public virtual int get_version () {
        return 1;
    }
}
