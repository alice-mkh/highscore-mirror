// This file is part of Highscore. License: GPL-3.0-or-later

// Reference: https://atarilynxvault.com/lynx
namespace Highscore.AtariLynx.Overrides {
    private static GameDatabase? db;

    internal Rotation? find_rotation_override (string md5) {
        if (unlikely (db == null))
            db = new GameDatabase ("atari-lynx-rotation");

        if (!db.has_record (md5))
            return null;

        var rotation_str = db.get_string (md5);
        var rotation = Rotation.from_string (rotation_str);
        if (unlikely (rotation == null))
            error ("Invalid rotation specified for %s: %s", md5, rotation_str);

        return rotation;
    }
}
