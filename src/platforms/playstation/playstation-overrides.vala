// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.PlayStation.Overrides {
    private static GameDatabase? controllers_db;
    private static GameDatabase? disc_sets_db;
    private static GameDatabase? missing_id_db;
    private static GameDatabase? quirks_db;
    private static GameDatabase? sbi_db;

    [Flags]
    internal enum ControllerFlags {
        DIGITAL,
        ANALOG,
        DUALSHOCK,
        DEFAULT = DIGITAL | ANALOG | DUALSHOCK;

        private static ControllerFlags? from_string_single (string str) {
            if (str == "digital")
                return DIGITAL;

            if (str == "analog")
                return ANALOG;

            if (str == "dualshock")
                return DUALSHOCK;

            return null;
        }

        public static ControllerFlags? from_string (string str) {
            var parts = str.split ("|");

            ControllerFlags ret = 0;

            foreach (var part in parts) {
                var pak = from_string_single (part.strip ());
                if (pak == null)
                    return null;

                ret |= pak;
            }

            return ret;
        }
    }

    [Flags]
    internal enum Quirks {
        // These games misbehave when switching between the standard and DualShock controllers
        ANALOG_TOGGLE_BUG;

        private static Quirks? from_string_single (string str) {
            if (str == "analog-toggle-bug")
                return ANALOG_TOGGLE_BUG;

            return null;
        }

        public static Quirks? from_string (string str) {
            var parts = str.split ("|");

            Quirks ret = 0;

            foreach (var part in parts) {
                var pak = from_string_single (part.strip ());
                if (pak == null)
                    return null;

                ret |= pak;
            }

            return ret;
        }
    }

    internal string[]? get_disc_set (string disc_id) {
        if (unlikely (disc_sets_db == null))
            disc_sets_db = new GameDatabase ("playstation-disc-sets");

        if (!disc_sets_db.has_record (disc_id))
            return null;

        return disc_sets_db.get_string_array (disc_id);
    }

    internal string? get_disc_id (string checksum) {
        if (unlikely (missing_id_db == null))
            missing_id_db = new GameDatabase ("playstation-missing-ids");

        if (!missing_id_db.has_record (checksum))
            return null;

        return missing_id_db.get_string (checksum);
    }

    internal Quirks get_quirks (string disc_id) {
        if (unlikely (quirks_db == null))
            quirks_db = new GameDatabase ("playstation-quirks");

        if (!quirks_db.has_record (disc_id))
            return 0;

        var str = quirks_db.get_string (disc_id);
        var quirks = Quirks.from_string (str);

        if (unlikely (quirks == null))
            error ("Invalid quirks: %s", str);

        return quirks;
    }

    internal bool get_needs_sbi (string disc_id) {
        if (unlikely (sbi_db == null))
            sbi_db = new GameDatabase ("playstation-sbi-games");

        return sbi_db.has_record (disc_id);
    }

    internal ControllerFlags get_controllers (string disc_id) {
        if (unlikely (controllers_db == null))
            controllers_db = new GameDatabase ("playstation-controllers");

        if (!controllers_db.has_record (disc_id))
            return DEFAULT;

        var str = controllers_db.get_string (disc_id);
        var flags = ControllerFlags.from_string (str);

        if (unlikely (flags == null))
            error ("Invalid controllers: %s", str);

        return flags;
    }
}
