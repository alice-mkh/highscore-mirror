// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Nes {
    private static GameDatabase? db;

    public struct GameData {
        System system;
        Accessory accessory;
    }

    public GameData find_game_data (string sha1) {
        if (db == null)
            db = new GameDatabase ("nes-game-data");

        if (!db.has_record (sha1))
            return { FAMICOM, NONE };

        var entry = db.get_string_array (sha1);

        assert (entry.length == 2);

        var system = System.from_string (entry[0]) ?? System.ANY;
        var accessory = Accessory.from_string (entry[1]) ?? Accessory.NONE;

        return { system, accessory };
    }
}
