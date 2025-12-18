// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Nintendo64 {
    public const uint8 DEFAULT_PLAYERS = 4;
    public const SupportedPaks DEFAULT_PAKS = MEMORY_PAK | RUMBLE_PAK;

    [Flags]
    public enum SupportedPaks {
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

    private static Json.Object? crc_data = null;
    private static Json.Object? md5_data = null;

    private Json.Array? find_game_data_do (string md5, uint64 crc) {
        if (crc_data == null)
            crc_data = JsonUtils.read_database ("nintendo-64-game-data-crc").get_object ();

        var crc_str = "%16llX".printf (crc);

        if (crc_data.has_member (crc_str))
            return crc_data.get_array_member (crc_str);

        if (md5_data == null)
            md5_data = JsonUtils.read_database ("nintendo-64-game-data-md5").get_object ();

        if (md5_data.has_member (md5))
            return md5_data.get_array_member (md5);

        return null;
    }

    public struct GameData {
        uint8 players;
        SupportedPaks paks;
    }

    public GameData find_game_data (string md5, uint64 crc) {
        var found_data = find_game_data_do (md5, crc);
        if (found_data == null)
            return { DEFAULT_PLAYERS, DEFAULT_PAKS };

        uint8 players = (uint8) found_data.get_int_element (0);
        var paks_str = found_data.get_string_element (1);
        var paks = SupportedPaks.from_string (paks_str);

        if (paks == null)
            error ("Unknown paks: %s", paks_str);

        return { players, paks };
    }
}
