// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.MasterSystem.Databases {
    [Flags]
    public enum SupportedAccessories {
        NONE,
        LIGHT_PHASER,
        PADDLE;

        public string to_string () {
            string[] strs = {};

            if (NONE in this)
                strs += "none";

            if (LIGHT_PHASER in this)
                strs += "light-phaser";

            if (PADDLE in this)
                strs += "paddle";

            return "%s".printf (string.joinv ("|", strs));
        }

        private static SupportedAccessories? from_string_single (string str) {
            if (str == "none")
                return NONE;

            if (str == "light-phaser")
                return LIGHT_PHASER;

            if (str == "paddle")
                return PADDLE;

            return null;
        }

        public static SupportedAccessories? from_string (string str) {
            var parts = str.split ("|");

            SupportedAccessories ret = 0;

            foreach (var part in parts) {
                var accessories = from_string_single (part.strip ());
                if (accessories == null)
                    return null;

                ret |= accessories;
            }

            return ret;
        }
    }

    public enum FMAudioSupport {
        REQUIRED,
        OPTIONAL,
        UNSUPPORTED,
        UNKNOWN,
    }

    private static GameDatabase? accessories_db;
    private static GameDatabase? fm_audio_db;

    public SupportedAccessories get_accessories (uint64 id) {
        if (unlikely (accessories_db == null))
            accessories_db = new GameDatabase ("master-system-accessories");

        var id_str = "%016llX".printf (id);
        if (!accessories_db.has_record (id_str))
            return NONE;

        var accessories_str = accessories_db.get_string (id_str);
        var accessories = SupportedAccessories.from_string (accessories_str);

        assert (accessories != null);

        return accessories;
    }

    public FMAudioSupport get_fm_audio_support (uint64 id) {
        if (unlikely (fm_audio_db == null))
            fm_audio_db = new GameDatabase ("master-system-fm-audio");

        var id_str = "%016llX".printf (id);
        if (!fm_audio_db.has_record (id_str))
            return UNKNOWN;

        var support = fm_audio_db.get_string (id_str);

        if (support == "required")
            return REQUIRED;

        if (support == "optional")
            return OPTIONAL;

        if (support == "unsupported")
            return UNSUPPORTED;

        return UNKNOWN;
    }
}
