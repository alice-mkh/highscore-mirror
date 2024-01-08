// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoy.Metadata : Object, GameMetadata {
    public string title { get; construct; }
    public bool supports_sgb { get; construct; }
    public bool supports_gbc { get; construct; }
    public bool requires_gbc { get; construct; }
    public bool is_nintendo { get; construct; }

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

    public Palette.GbcPalette? get_special_gbc_palette () {
        if (!is_nintendo)
            return null;

        if (requires_gbc)
            return null;

        return Overrides.find_gbc_palette (title);
    }

    public Palette.SgbPalette? get_special_sgb_palette () {
        if (!is_nintendo)
            return null;

        return Overrides.find_sgb_palette (title);
    }

    public bool is_gba_enhanced () {
        if (!supports_gbc)
            return false;

        return Overrides.is_gba_enhanced (title);
    }

    public bool is_sgb2_enhanced () {
        if (!supports_sgb)
            return false;

        return Overrides.is_sgb2_enhanced (title);
    }
}
