// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.PcEngine.Databases {
    internal enum SuperGrafxSupport {
        REQUIRED,
        OPTIONAL,
        NONE,
    }

    private static GameDatabase? sgx_db;

    internal SuperGrafxSupport get_supergrafx_support (Game game) {
        if (unlikely (sgx_db == null))
            sgx_db = new GameDatabase ("supergrafx-games");

        var md5 = game.uid.replace ("pc-engine-cd-", "").replace ("pc-engine-", "");

        if (!sgx_db.has_record (md5))
            return NONE;

        var support = sgx_db.get_string (md5);

        if (support == "required")
            return REQUIRED;

        if (support == "optional")
            return OPTIONAL;

        error ("Unknown value for %s: '%s'", md5, support);
    }
}
