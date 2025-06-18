// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.GameBoy.Palette {
    public const int GRAYSCALE[4] = { 0xFFFFFF, 0xAAAAAA, 0x555555, 0x000000 };

    public bool exists (string str) {
        if (str == "none" || str == "gbc-special" || str == "sgb-special")
            return true;

        var gbc = ManualGbcPalette.parse (str);
        if (gbc != null)
            return true;

        var sgb = SgbPalette.parse (str);
        if (sgb != null)
            return true;

        var custom = CustomPaletteManager.get_instance ().get_palette (str);
        if (custom != null)
            return true;

        return false;
    }

    public int[] get_colors (Game game, string str) {
        var metadata = game.metadata as Metadata;

        if (str == "none")
            return GRAYSCALE;

        if (str == "gbc-special") {
            var gbc = metadata.get_special_gbc_palette () ?? DEFAULT_GBC_PALETTE.get_palette ();

            return gbc.get_colors ();
        }

        if (str == "sgb-special") {
            var sgb = metadata.get_special_sgb_palette () ?? DEFAULT_SGB_PALETTE;

            return sgb.get_colors ();
        }

        var gbc = ManualGbcPalette.parse (str);
        if (gbc != null)
            return gbc.get_colors ();

        var sgb = SgbPalette.parse (str);
        if (sgb != null)
            return sgb.get_colors ();

        var custom = CustomPaletteManager.get_instance ().get_palette (str);
        if (custom != null)
            return custom.get_colors ();

        return GRAYSCALE;
    }

    public inline bool get_has_obj0_colors (int[] colors) {
        if (colors.length == 4)
            return false;

        return colors[0] != colors[4] ||
               colors[1] != colors[5] ||
               colors[2] != colors[6] ||
               colors[3] != colors[7];
    }

    public inline bool get_has_obj1_colors (int[] colors) {
        if (colors.length == 4)
            return false;

        return colors[0] != colors[8] ||
               colors[1] != colors[9] ||
               colors[2] != colors[10] ||
               colors[3] != colors[11];
    }

    public inline bool get_obj0_obj1_differ (int[] colors) {
        if (colors.length == 4)
            return false;

        return colors[4] != colors[8] ||
               colors[5] != colors[9] ||
               colors[6] != colors[10] ||
               colors[7] != colors[11];
    }

    public inline bool get_uses_sprite_colors (int[] colors) {
        return get_has_obj0_colors (colors) ||
               get_has_obj1_colors (colors);
    }
}
