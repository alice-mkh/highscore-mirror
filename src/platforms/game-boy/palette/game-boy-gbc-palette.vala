// This file is part of Highscore. License: GPL-3.0+.

// Documentation: https://tcrf.net/Notes:Game_Boy_Color_Bootstrap_ROM
namespace Highscore.GameBoy {
    private static Regex? gbc_regex = null;

    public struct GbcPalette {
        uint8 entry;
        uint8 shuffle_flags;

        public bool has_distinct_obj0 () {
            return (shuffle_flags & 1) > 0;
        }

        public bool has_distinct_obj1 () {
            return shuffle_flags == 2 || shuffle_flags == 4 || shuffle_flags == 5;
        }

        public int[] get_display_colors () {
            var colors = get_colors ();
            int[] ret = {};

            int obj0_index = shuffle_flags &  1;
            int obj1_index = shuffle_flags >> 1;

            // Always have bg colors
            for (int i = 0; i < 4; i++)
                ret += colors[i];

            if (obj0_index > 0) {
                for (int i = 4; i < 8; i++)
                    ret += colors[i];
            }

            if (obj1_index > 0 && obj1_index != obj0_index) {
                for (int i = 8; i < 12; i++)
                    ret += colors[i];
            }

            return ret;
        }

        public int[] get_colors () {
            assert (entry <= MAX_GBC_ENTRY);
            assert (shuffle_flags <= MAX_GBC_FLAGS);

            int entry_start = entry * 12;

            if (shuffle_flags == 0) {
                return {
                    GBC_PALETTES[entry_start],
                    GBC_PALETTES[entry_start + 1],
                    GBC_PALETTES[entry_start + 2],
                    GBC_PALETTES[entry_start + 3],
                };
            }

            // Always use the first row for background,
            // and vary the rest depending on the shuffle flags
            int bg_index = entry_start;
            int obj0_index = entry_start + (shuffle_flags &  1) * 4;
            int obj1_index = entry_start + (shuffle_flags >> 1) * 4;

            return {
                GBC_PALETTES[bg_index],
                GBC_PALETTES[bg_index + 1],
                GBC_PALETTES[bg_index + 2],
                GBC_PALETTES[bg_index + 3],

                GBC_PALETTES[obj0_index],
                GBC_PALETTES[obj0_index + 1],
                GBC_PALETTES[obj0_index + 2],
                GBC_PALETTES[obj0_index + 3],

                GBC_PALETTES[obj1_index],
                GBC_PALETTES[obj1_index + 1],
                GBC_PALETTES[obj1_index + 2],
                GBC_PALETTES[obj1_index + 3],
            };
        }
    }

    public enum ManualGbcPalette {
        UP,   LEFT,   DOWN,   RIGHT,
        UP_A, LEFT_A, DOWN_A, RIGHT_A,
        UP_B, LEFT_B, DOWN_B, RIGHT_B;

        public GbcPalette get_palette () {
            return MANUAL_GBC_PALETTE_INFO[this].palette;
        }

        public int[] get_colors () {
            return get_palette ().get_colors ();
        }

        public int[] get_display_colors () {
            return get_palette ().get_display_colors ();
        }

        public string get_id () {
            return MANUAL_GBC_PALETTE_INFO[this].id;
        }

        public string get_name () {
            return MANUAL_GBC_PALETTE_INFO[this].name;
        }

        public int get_preview_bg_color () {
            return MANUAL_GBC_PALETTE_INFO[this].preview_bg_color;
        }

        public int get_preview_fg_color () {
            return MANUAL_GBC_PALETTE_INFO[this].preview_fg_color;
        }

        public static ManualGbcPalette[] all () {
            return {
                UP,   LEFT,   DOWN,   RIGHT,
                UP_A, LEFT_A, DOWN_A, RIGHT_A,
                UP_B, LEFT_B, DOWN_B, RIGHT_B
            };
        }

        public static ManualGbcPalette? parse (string str) {
            if (str == "gbc-default")
                return DEFAULT_GBC_PALETTE;

            for (int i = 0; i < MANUAL_GBC_PALETTE_INFO.length; i++) {
                var palette = MANUAL_GBC_PALETTE_INFO[i];

                if (str == palette.id)
                    return i;
            }

            if (gbc_regex == null) {
                try {
                    gbc_regex = new Regex ("gbc\\((up|left|down|right)(-[ab])?\\)");
                } catch (Error e) {
                    error ("Invalid regex: %s", e.message);
                }
            }

            MatchInfo info;
            if (gbc_regex.match (str, 0, out info)) {
                string dir = info.fetch (1);
                string mod = info.fetch (2);

                int dir_index;
                if (dir == "up")
                    dir_index = 0;
                else if (dir == "left")
                    dir_index = 1;
                else if (dir == "down")
                    dir_index = 2;
                else if (dir == "right")
                    dir_index = 3;
                else
                    assert_not_reached ();

                int mod_index;
                if (mod == "")
                    mod_index = 0;
                else if (mod == "-a")
                    mod_index = 1;
                else if (mod == "-b")
                    mod_index = 2;
                else
                    assert_not_reached ();

                return mod_index * 4 + dir_index;
            }

            return null;
        }
    }

    private struct ManualGbcPaletteInfo {
        GbcPalette palette;
        int preview_bg_color;
        int preview_fg_color;
        string id;
        string name;
    }

    private const ManualGbcPaletteInfo[] MANUAL_GBC_PALETTE_INFO = {
        {{ 0x12, 0 }, 0xF7C5A5, 0x843100, "brown",       N_("Brown")       }, // UP
        {{ 0x18, 5 }, 0x63A5FF, 0x0000FF, "blue",        N_("Blue")        }, // LEFT
        {{ 0x17, 0 }, 0xFFFFA5, 0xFF00FF, "pale-yellow", N_("Pale yellow") }, // DOWN
        {{ 0x05, 0 }, 0x7BFF31, 0xFF0000, "green",       N_("Green"),      }, // RIGHT
        {{ 0x10, 5 }, 0xFF8484, 0xE60000, "red",         N_("Red"),        }, // UP_A
        {{ 0x0D, 5 }, 0x8C8CDE, 0x52528C, "dark-blue",   N_("Dark blue")   }, // LEFT_A
        {{ 0x07, 0 }, 0xFFFF00, 0xFF0000, "orange",      N_("Orange"),     }, // DOWN_A
        {{ 0x1C, 3 }, 0x7BFF31, 0x0000FF, "dark-green",  N_("Dark green")  }, // RIGHT_A
        {{ 0x19, 3 }, 0xA58452, 0x6B5231, "dark-brown",  N_("Dark brown")  }, // UP_B
        {{ 0x16, 0 }, 0x949494, 0x000000, "gray",        N_("Gray")        }, // LEFT_B
        {{ 0x1A, 5 }, 0xFFFF3A, 0x3A2900, "yellow",      N_("Yellow")      }, // DOWN_B
        {{ 0x13, 0 }, 0x000000, 0xFFFF00, "reverse",     N_("Reverse")     }, // RIGHT_B
    };

    public const ManualGbcPalette DEFAULT_GBC_PALETTE = RIGHT_A;
}
