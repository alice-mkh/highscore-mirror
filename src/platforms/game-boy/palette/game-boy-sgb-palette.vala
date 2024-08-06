// This file is part of Highscore. License: GPL-3.0+.

namespace Highscore.GameBoy {
    private static Regex? sgb_regex = null;

    public const SgbPalette DEFAULT_SGB_PALETTE = 1_A;

    public enum SgbPalette {
        1_A, 1_B, 1_C, 1_D, 1_E, 1_F, 1_G, 1_H,
        2_A, 2_B, 2_C, 2_D, 2_E, 2_F, 2_G, 2_H,
        3_A, 3_B, 3_C, 3_D, 3_E, 3_F, 3_G, 3_H,
        4_A, 4_B, 4_C, 4_D, 4_E, 4_F, 4_G, 4_H;

        public int[] get_colors () {
            return SgbPaletteCode.parse_preset (this);
        }

        public string get_id () {
            var name = get_name ();

            return @"sgb($name)";
        }

        public string get_name () {
            char column = 'A' + (char) this % 8;
            int row = this / 8 + 1;

            return @"$row-$column";
        }

        public static SgbPalette[] all () {
            return {
                1_A, 1_B, 1_C, 1_D, 1_E, 1_F, 1_G, 1_H,
                2_A, 2_B, 2_C, 2_D, 2_E, 2_F, 2_G, 2_H,
                3_A, 3_B, 3_C, 3_D, 3_E, 3_F, 3_G, 3_H,
                4_A, 4_B, 4_C, 4_D, 4_E, 4_F, 4_G, 4_H,
            };
        }

        public static SgbPalette? parse (string str) {
            if (str == "sgb-default")
                return 1_A;

            if (sgb_regex == null) {
                try {
                    sgb_regex = new Regex ("sgb\\(([1-8])-([A-H])\\)");
                } catch (Error e) {
                    error ("Invalid regex: %s", e.message);
                }
            }

            MatchInfo info;
            if (sgb_regex.match (str, 0, out info)) {
                int row = info.fetch (1)[0] - '1';
                int column = info.fetch (2)[0] - 'A';

                return row * 8 + column;
            }

            return null;
        }
    }
}
