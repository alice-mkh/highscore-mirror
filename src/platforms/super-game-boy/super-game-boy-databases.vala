// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.SuperGameBoy.Databases {
    private static GameDatabase? multitap_db;

    internal uint get_multitap_players (string title) {
        if (unlikely (multitap_db == null))
            multitap_db = new GameDatabase ("super-game-boy-multitap");

        if (!multitap_db.has_record (title))
            return Hs.SUPER_NES_DEFAULT_PLAYERS;

        return multitap_db.get_int (title);
    }
}
