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

    public bool parse (
        string str,
        out int[]? colors = null,
        out SimplePalette? simple = null,
        out ManualGbcPalette? gbc = null,
        out SgbPalette? sgb = null
    ) {
        simple = SimplePalette.parse (str);
        gbc = null;
        sgb = null;

        if (simple != null) {
            colors = simple.get_colors ();
            return true;
        }

        gbc = ManualGbcPalette.parse (str);

        if (gbc != null) {
            colors = gbc.get_colors ();
            return true;
        }

        sgb = SgbPalette.parse (str);

        if (sgb != null) {
            colors = sgb.get_colors ();
            return true;
        }

        colors = SimplePalette.GRAYSCALE.get_colors ();
        return false;
    }
}
