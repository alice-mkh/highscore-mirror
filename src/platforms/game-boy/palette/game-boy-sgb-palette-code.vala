// This file is part of Highscore. License: GPL-3.0+.

// Documentation: https://gamefaqs.gamespot.com/snes/588731-super-game-boy/faqs/58647
namespace Highscore.GameBoy.SgbPaletteCode {
    private static Regex? code_regex;

    public bool is_valid_code (string code) {
        if (code_regex == null) {
            try {
                code_regex = new Regex ("^[0-9]{4}-[0-9]{4}-[0-9]{4}$");
            } catch (Error e) {
                error ("Invalid regex: %s", e.message);
            }
        }

        return code_regex.match (code, 0, null);
    }

    public int[]? parse (string code) {
        if (!is_valid_code (code))
            return null;

        var digits = code.replace ("-", "");

        int[] numbers = {};

        for (int i = 0; i < 4; i++) {
            var group = digits.substring (i * 3, 3);

            numbers += int.parse (group);
        }

        return parse_numbers (numbers);
    }

    private int parse_editor_index (int index, int i) {
        int hue = index / 64;
        int shade = index % 64;

        if (shade == 52)
            shade = 51;

        if (shade > 51 || hue >= 8)
            return parse_preset_index (FIRST_PRESET_INDEX, i);

        int lookup_index = hue * 52 + shade;

        assert (lookup_index < EDIT_MODE_COLORS.length);

        return EDIT_MODE_COLORS[lookup_index];
    }

    private int parse_preset_index (int index, int i) {
        index -= 512;

        int shade = index / 64;
        int preset = index % 64;

        if (preset == 32)
            preset = 0;

        // Dead values, fall back to default color
        if (shade >= 7 || preset > 32)
            return parse_preset_index (FIRST_PRESET_INDEX, i);

        int lookup_index = (preset * 7 + shade) * 4 + i;

        assert (lookup_index < PRESET_PALETTES.length);

        return PRESET_PALETTES[lookup_index];
    }

    private int[] parse_numbers (int[] numbers) {
        int colors[4];

        for (int i = 0; i < 4; i++) {
            int index = numbers[i];

            if (index < 512)
                colors[i] = parse_editor_index (index, i);
            else
                colors[i] = parse_preset_index (index, i);
        }

        return colors;
    }

    public int[] parse_preset (int index) {
        int colors[4];

        for (int i = 0; i < 4; i++)
            colors[i] = parse_preset_index (FIRST_PRESET_INDEX + index, i);

        return colors;
    }
}
