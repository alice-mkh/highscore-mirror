// This file is part of Highscore. License: GPL-3.0+.

namespace Highscore.GameBoy.Palette {
    private struct SimplePaletteInfo {
        int colors[4];
        string id;
        string name;
    }

    // Values copied from mGBA
    private const SimplePaletteInfo[] SIMPLE_PALETTES = {
        {{ 0xF8F8F8, 0xA8A8A8, 0x505050, 0x000000 }, "grayscale", N_("Grayscale") },
        {{ 0x88A048, 0x486830, 0x284020, 0x182808 }, "dmg",       N_("Game Boy") },
        {{ 0xA0B0A0, 0x809880, 0x486050, 0x182820 }, "pocket",    N_("Game Boy Pocket") },
        {{ 0x78F0F8, 0x58E0E0, 0x18B0A8, 0x007870 }, "light",     N_("Game Boy Light") },
    };

    public enum SimplePalette {
        GRAYSCALE, GAME_BOY, GAME_BOY_POCKET, GAME_BOY_LIGHT;

        public int[] get_colors () {
            return SIMPLE_PALETTES[this].colors;
        }

        public string get_id () {
            return SIMPLE_PALETTES[this].id;
        }

        public string get_name () {
            return SIMPLE_PALETTES[this].name;
        }

        public static SimplePalette[] all () {
            return {
                GRAYSCALE, GAME_BOY, GAME_BOY_POCKET, GAME_BOY_LIGHT,
            };
        }

        public static SimplePalette? parse (string str) {
            for (int i = 0; i < SIMPLE_PALETTES.length; i++) {
                var palette = SIMPLE_PALETTES[i];

                if (str == palette.id)
                    return i;
            }

            return null;
        }
    }

    public bool exists (string str) {
        if (str == "gbc-special" || str == "sgb-special")
            return true;

        var simple = SimplePalette.parse (str);
        if (simple != null)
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

    public int[] get_colors (string str) {
        var simple = SimplePalette.parse (str);
        if (simple != null)
            return simple.get_colors ();

        var gbc = ManualGbcPalette.parse (str);
        if (gbc != null)
            return gbc.get_colors ();

        var sgb = SgbPalette.parse (str);
        if (sgb != null)
            return sgb.get_colors ();

        var custom = CustomPaletteManager.get_instance ().get_palette (str);
        if (custom != null)
            return custom.get_colors ();

        return SimplePalette.GRAYSCALE.get_colors ();
    }

    public int[] get_colors_with_overrides (Metadata metadata, string str) {
        if (str == "gbc-special") {
            var gbc = metadata.get_special_gbc_palette () ?? DEFAULT_GBC_PALETTE.get_palette ();

            return gbc.get_colors ();
        }

        if (str == "sgb-special") {
            var sgb = metadata.get_special_sgb_palette () ?? DEFAULT_SGB_PALETTE;

            return sgb.get_colors ();
        }

        return get_colors (str);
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
