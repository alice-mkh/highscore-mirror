// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameBoyGame : Game {
    public GameBoyHeader header { get; construct; }

    public GameBoyGame (File file, Platform platform, string uid, string title, GameBoyHeader header) {
        Object (file: file, platform: platform, uid: uid, title: title, header: header);
    }

    public GameBoyPalette.GbcPalette? get_special_gbc_palette () {
        if (!header.is_nintendo)
            return null;

        if (header.supports_gbc)
            return null;

        return GameBoyOverrides.find_gbc_palette (header.title);
    }

    public GameBoyPalette.SgbPalette? get_special_sgb_palette () {
        if (!header.is_nintendo)
            return null;

        if (header.supports_sgb)
            return null;

        return GameBoyOverrides.find_sgb_palette (header.title);
    }

    public bool is_gba_enhanced () {
        if (!header.supports_gbc)
            return false;

        return GameBoyOverrides.is_gba_enhanced (header.title);
    }

    public bool is_sgb2_enhanced () {
        if (!header.supports_sgb)
            return false;

        return GameBoyOverrides.is_sgb2_enhanced (header.title);
    }
}
