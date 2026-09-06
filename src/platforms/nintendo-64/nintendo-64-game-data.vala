// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Nintendo64 {
    internal const uint8 DEFAULT_PLAYERS = 4;
    internal const SupportedPaks DEFAULT_PAKS = MEMORY_PAK | RUMBLE_PAK;

    [Flags]
    internal enum SupportedPaks {
        MEMORY_PAK,
        RUMBLE_PAK,
        TRANSFER_PAK,
        BIO_SENSOR;

        public string to_string () {
            string[] strs = {};

            if (MEMORY_PAK in this)
                strs += "memory-pak";
            if (RUMBLE_PAK in this)
                strs += "rumble-pak";
            if (TRANSFER_PAK in this)
                strs += "transfer-pak";
            if (BIO_SENSOR in this)
                strs += "bio-sensor";

            return "%s".printf (string.joinv ("|", strs));
        }

        private static SupportedPaks? from_string_single (string str) {
            if (str == "memory-pak")
                return MEMORY_PAK;

            if (str == "rumble-pak")
                return RUMBLE_PAK;

            if (str == "transfer-pak")
                return TRANSFER_PAK;

            if (str == "bio-sensor")
                return BIO_SENSOR;

            return null;
        }

        public static SupportedPaks? from_string (string str) {
            var parts = str.split ("|");

            SupportedPaks ret = 0;

            foreach (var part in parts) {
                var pak = from_string_single (part.strip ());
                if (pak == null)
                    return null;

                ret |= pak;
            }

            return ret;
        }
    }

    private static GameDatabase? crc_db;
    private static GameDatabase? md5_db;

    internal struct GameData {
        uint8 players;
        SupportedPaks paks;
    }

    private GameData get_game_data_from_db (GameDatabase db, string key) {
        uint8 players = (uint8) db.get_array_int_element (key, 0);
        var paks_str = db.get_array_string_element (key, 1);
        var paks = SupportedPaks.from_string (paks_str);

        if (unlikely (paks == null))
            error ("Unknown paks: %s", paks_str);

        return { players, paks };
    }

    internal GameData find_game_data (string md5, uint64 crc) {
        if (unlikely (crc_db == null))
            crc_db = new GameDatabase ("nintendo-64-game-data-crc");

        var crc_str = "%16llX".printf (crc);

        if (crc_db.has_record (crc_str))
            return get_game_data_from_db (crc_db, crc_str);

        if (unlikely (md5_db == null))
            md5_db = new GameDatabase ("nintendo-64-game-data-md5");

        if (md5_db.has_record (md5))
            return get_game_data_from_db (md5_db, md5);

        return { DEFAULT_PLAYERS, DEFAULT_PAKS };
    }
}
