// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoy.Metadata : Object, GameMetadata {
    public string title { get; set; }
    public bool supports_sgb { get; set; }
    public bool supports_gbc { get; set; }
    public bool requires_gbc { get; set; }
    public bool is_nintendo { get; set; }

    public Metadata (
        string title,
        bool supports_sgb,
        bool supports_gbc,
        bool requires_gbc,
        bool is_nintendo
    ) {
        Object (
            title: title,
            supports_sgb: supports_sgb,
            supports_gbc: supports_gbc,
            requires_gbc: requires_gbc,
            is_nintendo: is_nintendo
        );
    }

    public Metadata.empty () {}

    public bool is_gba_enhanced () {
        if (!supports_gbc)
            return false;

        return Overrides.is_gba_enhanced (title);
    }

    protected VariantType serialize_type () {
        return new VariantType.tuple ({
            VariantType.BYTESTRING,
            VariantType.BOOLEAN,
            VariantType.BOOLEAN,
            VariantType.BOOLEAN,
            VariantType.BOOLEAN
        });
    }

    protected Variant serialize () {
        return new Variant.tuple ({
            new Variant.bytestring (title),
            supports_sgb,
            supports_gbc,
            requires_gbc,
            is_nintendo,
        });
    }

    protected void deserialize (Variant variant) {
        title = variant.get_child_value (0).get_bytestring ();
        supports_sgb = variant.get_child_value (1).get_boolean ();
        supports_gbc = variant.get_child_value (2).get_boolean ();
        requires_gbc = variant.get_child_value (3).get_boolean ();
        is_nintendo = variant.get_child_value (4).get_boolean ();
    }

    public Hs.GameBoyModel get_default_model () {
        if (supports_gbc) {
            if (is_gba_enhanced ())
                return GAME_BOY_ADVANCE;

            return GAME_BOY_COLOR;
        }

        return GAME_BOY;
    }

    public Hs.GameBoyModel[] get_supported_models () {
        Hs.GameBoyModel[] models = {};

        if (!requires_gbc)
            models += Hs.GameBoyModel.GAME_BOY;

        models += Hs.GameBoyModel.GAME_BOY_COLOR;

        if (is_gba_enhanced ())
            models += Hs.GameBoyModel.GAME_BOY_ADVANCE;

        if (!requires_gbc) {
            models += Hs.GameBoyModel.SUPER_GAME_BOY;
            models += Hs.GameBoyModel.SUPER_GAME_BOY_2;
        }

        return models;
    }
}
