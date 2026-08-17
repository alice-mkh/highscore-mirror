// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoy.Metadata : Object, GameMetadata {
    public string title { get; set; }
    public bool supports_sgb { get; set; }
    public bool supports_gbc { get; set; }
    public bool requires_gbc { get; set; }

    public Metadata (
        string title,
        bool supports_sgb,
        bool supports_gbc,
        bool requires_gbc
    ) {
        Object (
            title: title,
            supports_sgb: supports_sgb,
            supports_gbc: supports_gbc,
            requires_gbc: requires_gbc
        );
    }

    public Metadata.empty () {}

    public override int get_version () {
        return 2;
    }

    protected VariantType serialize_type () {
        return new VariantType.tuple ({
            VariantType.BYTESTRING,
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
            requires_gbc
        });
    }

    protected void deserialize (Variant variant) {
        title = variant.get_child_value (0).get_bytestring ();
        supports_sgb = variant.get_child_value (1).get_boolean ();
        supports_gbc = variant.get_child_value (2).get_boolean ();
        requires_gbc = variant.get_child_value (3).get_boolean ();
    }

    public Hs.GameBoyModel get_default_model () {
        if (supports_gbc) {
            if (is_gba_enhanced ())
                return AGB;

            return CGB;
        }

        return DMG;
    }

    private bool is_gba_enhanced () {
        if (!supports_gbc)
            return false;

        var db = new GameDatabase ("game-boy-gba-games");

        return db.has_record (title);
    }

    public Hs.GameBoyModel[] get_supported_models () {
        Hs.GameBoyModel[] models = {};

        if (!requires_gbc) {
            models += Hs.GameBoyModel.DMG;
            models += Hs.GameBoyModel.MGB;
        }

        models += Hs.GameBoyModel.CGB;

        if (is_gba_enhanced ())
            models += Hs.GameBoyModel.AGB;

        if (!requires_gbc) {
            models += Hs.GameBoyModel.SGB;
            models += Hs.GameBoyModel.SGB2;
        }

        return models;
    }

    public VideoFilterCategory get_effective_filter_categories () {
        var models = get_supported_models ();

        if (Hs.GameBoyModel.SGB in models ||
            Hs.GameBoyModel.SGB2 in models) {
            return CONSOLE | HANDHELD;
        }

        return HANDHELD;
    }
}
