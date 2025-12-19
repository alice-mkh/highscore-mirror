// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.PlayStation.Overrides {
    private static Json.Object? disc_sets_db = null;
    private static Json.Object? missing_id_db = null;
    private static Json.Object? quirks_db = null;
    private static Json.Object? sbi_db = null;

    [Flags]
    public enum ControllerFlags {
        DIGITAL,
        ANALOG,
        DUALSHOCK,
        DEFAULT = DIGITAL | ANALOG | DUALSHOCK,
    }

    [Flags]
    public enum Quirks {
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

    public string[]? get_disc_set (string disc_id) {
        if (disc_sets_db == null)
            disc_sets_db = JsonUtils.read_database ("playstation-disc-sets").get_object ();

        if (!disc_sets_db.has_member (disc_id))
            return null;

        var array = disc_sets_db.get_array_member (disc_id);
        string[] ret = {};

        for (uint i = 0; i < array.get_length (); i++)
            ret += array.get_string_element (i);

        return ret;
    }

    public string? get_disc_id (string checksum) {
        if (missing_id_db == null)
            missing_id_db = JsonUtils.read_database ("playstation-missing-id").get_object ();

        if (!missing_id_db.has_member (checksum))
            return null;

        return missing_id_db.get_string_member (checksum);
    }

    public Quirks get_quirks (string disc_id) {
        if (quirks_db == null)
            quirks_db = JsonUtils.read_database ("playstation-quirks").get_object ();

        if (!quirks_db.has_member (disc_id))
            return 0;

        var str = quirks_db.get_string_member (disc_id);
        var quirks = Quirks.from_string (str);

        if (quirks == null)
            error ("Invalid quirks: %s", str);

        return quirks;
    }

    public bool get_needs_sbi (string disc_id) {
        if (sbi_db == null)
            sbi_db = JsonUtils.read_database ("playstation-sbi-games").get_object ();

        return sbi_db.has_member (disc_id);
    }

    private inline GameInputEntry? get_game_entry (string disc_id) {
        void *ret = Posix.bsearch (
            disc_id,
            GAME_INPUT_DATA,
            GAME_INPUT_DATA.length,
            sizeof (GameInputEntry),
            (a, b) => {
                var needle = (string) a;
                var entry = (GameInputEntry *) b;

                return strcmp (needle, entry.disc_id);
            }
        );

        if (ret == null)
            return null;

        return * ((GameInputEntry *) ret);
    }

    public ControllerFlags get_controllers (string disc_id) {
        var entry = get_game_entry (disc_id);

        if (entry == null)
            return DEFAULT;

        return entry.controllers;
    }
}
