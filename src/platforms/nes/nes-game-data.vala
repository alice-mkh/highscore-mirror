// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Nes {
    private static GameDatabase? db;

    internal struct GameData {
        System system;
        Accessory accessory;
    }

    internal GameData find_game_data (string sha1) {
        if (unlikely (db == null))
            db = new GameDatabase ("nes-game-data");

        if (!db.has_record (sha1))
            return { FAMICOM, NONE };

        var system_str = db.get_array_string_element (sha1, 0);
        var system = System.from_string (system_str) ?? System.ANY;

        var accessory_str = db.get_array_string_element (sha1, 1);
        var accessory = Accessory.from_string (accessory_str) ?? Accessory.NONE;

        return { system, accessory };
    }
}
