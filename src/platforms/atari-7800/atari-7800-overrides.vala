// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Atari7800.Overrides {
    private static GameDatabase? db;

    internal Hs.Atari7800Controller?[] find_controllers (string md5) {
        if (unlikely (db == null))
            db = new GameDatabase ("atari-7800-controllers");

        if (!db.has_record (md5))
            return { null, null };

        var controllers = db.get_string_array (md5);

        assert (controllers.length == 2);

        Hs.Atari7800Controller? ret[2];
        for (int i = 0; i < 2; i++)
            ret[i] = Controller.from_string (controllers[i]);

        return ret;
    }
}
