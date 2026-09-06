// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.SuperNes.Databases {
    private static GameDatabase? titles_db;
    private static GameDatabase? multitap_db;

    internal string? get_title_override (string md5) {
        if (unlikely (titles_db == null))
            titles_db = new GameDatabase ("super-nes-title-overrides");

        if (!titles_db.has_record (md5))
            return null;

        return titles_db.get_string (md5);
    }

    internal uint get_multitap_players (string title) {
        if (unlikely (multitap_db == null))
            multitap_db = new GameDatabase ("super-nes-multitap");

        if (!multitap_db.has_record (title))
            return Hs.SUPER_NES_DEFAULT_PLAYERS;

        return multitap_db.get_int (title);
    }
}
