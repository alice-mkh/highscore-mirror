// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoy.Game : Highscore.Game {
    public Header header { get; construct; }

    public Game (File file, Platform platform, string uid, string title, Header header) {
        Object (file: file, platform: platform, uid: uid, title: title, header: header);
    }

    public Palette.GbcPalette? get_special_gbc_palette () {
        if (!header.is_nintendo)
            return null;

        if (header.requires_gbc)
            return null;

        return Overrides.find_gbc_palette (header.title);
    }

    public Palette.SgbPalette? get_special_sgb_palette () {
        if (!header.is_nintendo)
            return null;

        return Overrides.find_sgb_palette (header.title);
    }

    public bool is_gba_enhanced () {
        if (!header.supports_gbc)
            return false;

        return Overrides.is_gba_enhanced (header.title);
    }

    public bool is_sgb2_enhanced () {
        if (!header.supports_sgb)
            return false;

        return Overrides.is_sgb2_enhanced (header.title);
    }
}
