// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Nes {
    private static Json.Object? game_data = null;

    public struct GameData {
        System system;
        Accessory accessory;
    }

    private Json.Array? find_entry (string sha1) {
        if (game_data == null)
            game_data = JsonUtils.read_database ("nes-game-data").get_object ();

        if (!game_data.has_member (sha1))
            return null;

        return game_data.get_array_member (sha1);
    }

    public GameData find_game_data (string sha1) {
        var entry = find_entry (sha1);
        if (entry == null)
            return { FAMICOM, NONE };

        var system_str = entry.get_string_element (0);
        var accessory_str = entry.get_string_element (1);

        var system = System.from_string (system_str) ?? System.ANY;
        var accessory = Accessory.from_string (accessory_str) ?? Accessory.NONE;

        return { system, accessory };
    }
}
