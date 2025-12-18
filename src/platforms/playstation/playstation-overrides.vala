// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.PlayStation.Overrides {
    private static Json.Object? missing_id_db = null;
    private static Json.Object? sbi_db = null;

    [Flags]
    public enum ControllerFlags {
        DIGITAL,
        ANALOG,
        DUALSHOCK,
        DEFAULT = DIGITAL | ANALOG | DUALSHOCK,
    }

    // These games misbehave when switching between the standard and DualShock controllers.
    private const string[] CONTROLLER_SWITCH_PROBLEM_GAMES = {
        "SLES-00658", // Need for Speed II [E][F][G][I][S][Se]
        "SLES-00880", // NASCAR 98 [G]
        "SLES-00905", // NASCAR 98 [E]
        "SLES-01154", // Need for Speed III — Hot Pursuit [E][F][G][I][S][Se]
        "SLPS-01295", // NASCAR 98 [J]
        "SLUS-00276", // Need for Speed II [E][F][G][I][S][Se]
        "SLUS-00521", // NASCAR 98 [E]
        "SLUS-00620", // Need for Speed III — Hot Pursuit [E][F][G][I][S][Se]
        "SLUS-00647", // NASCAR 98 — Collector's Edition [E]
    };

    public string? get_disc_id (string checksum) {
        if (missing_id_db == null)
            missing_id_db = JsonUtils.read_database ("playstation-missing-id").get_object ();

        if (!missing_id_db.has_member (checksum))
            return null;

        return missing_id_db.get_string_member (checksum);
    }

    public bool get_needs_sbi (string disc_id) {
        if (sbi_db == null)
            sbi_db = JsonUtils.read_database ("playstation-sbi-games").get_object ();

        return sbi_db.has_member (disc_id);
    }

    public bool should_avoid_switching_controller (string disc_id) {
        void *ret = Posix.bsearch (
            disc_id,
            CONTROLLER_SWITCH_PROBLEM_GAMES,
            CONTROLLER_SWITCH_PROBLEM_GAMES.length,
            sizeof (string),
            (a, b) => {
                var needle = (string) a;
                var hay_pointer = (string **) b;

                return strcmp (needle, *hay_pointer);
            }
        );

        return ret != null;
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
