// This file is part of Highscore. License: GPL-3.0-or-later

// Reference: https://atarilynxvault.com/lynx
namespace Highscore.AtariLynx.Overrides {
    private static Json.Object? rotation_overrides = null;

    public Rotation? find_rotation_override (string md5) {
        if (rotation_overrides == null)
            rotation_overrides = JsonUtils.read_database ("atari-lynx-rotation").get_object ();

        if (!rotation_overrides.has_member (md5))
            return null;

        var rotation_str = rotation_overrides.get_string_member (md5);
        var rotation = Rotation.from_string (rotation_str);
        if (rotation == null)
            error ("Invalid rotation specified for %s: %s", md5, rotation_str);

        return rotation;
    }
}
