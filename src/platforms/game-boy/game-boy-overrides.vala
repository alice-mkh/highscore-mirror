// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.GameBoy.Overrides {
    private const string[] GBA_ENHANCED_GAMES = {
        "SHANTAE",     // Shantae
        "WENDY",       // Wendy - Every Witch Way
        "ZELDA DIN",   // Legend of Zelda, The - Oracle of Seasons / Zelda no Densetsu - Fushigi no Kinomi - Daichi no Shou
        "ZELDA NAYRU", // Legend of Zelda, The - Oracle of Ages / Zelda no Densetsu - Fushigi no Kinomi - Jikuu no Shou
    };

    private const string[] SGB2_ENHANCED_GAMES = {
        "TETRIS DX", // Tetris DX
    };

    public bool is_gba_enhanced (string title) {
        return title in GBA_ENHANCED_GAMES;
    }

    public bool is_sgb2_enhanced (string title) {
        return title in SGB2_ENHANCED_GAMES;
    }
}
