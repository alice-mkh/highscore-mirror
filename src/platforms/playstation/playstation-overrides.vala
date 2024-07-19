// This file is part of Highscore. License: GPL-3.0+.

namespace Highscore.PlayStation.Overrides {
    private struct DiscIdOverride {
        string checksum;
        string disc_id;
    }

    // Provide missing disc IDs for games using PSX.EXE
    private const DiscIdOverride[] DISC_ID_OVERRIDES = {
        { "366db16c997cc26e83a465d55eee7bd1", "SLPS-00001" }, // Ridge Racer (Japan)
        { "4013da4d717d4e45a892faa5efb2aebc", "SLPS-00134" }, // D no Shokutaku - Complete Graphics (Disc 2)
        { "4e9ab8c606910cf293c9240aebc07f4e", "SLPS-00061" }, // Ace Combat (Japan)
        { "6674c5259b301c14cf157028cba0c670", "SLPS-00057" }, // Cyberwar (Disc 3)
        { "7620e782155be39a27dca64f28bea831", "SLPS-00056" }, // Cyberwar (Disc 2)
        { "91bd86487f7b70741825b6305830cdcd", "SLPS-00133" }, // D no Shokutaku - Complete Graphics (Disc 1)
        { "a4b4141958826cfbbad282e695f46a98", "SLPS-91020" }, // Tekken (Playstation the Best) (Japan)
        { "c281d3cedabbbf0fe2f3c444f8b0f88a", "SLPS-00071" }, // 3x3 Eyes - Kyuusei Koushu (Disc 1)
        { "c2e60f02a1736b1b2713ffdf19066723", "SLPS-00072" }, // 3x3 Eyes - Kyuusei Koushu (Disc 2)
        { "cc6129d6a6fc9db8718343379b5c8dd1", "SLPS-00055" }, // Cyberwar (Disc 1)
        { "df18210b3f2ec7f3bfa21dbd180046c6", "SLPS-00135" }, // D no Shokutaku - Complete Graphics (Disc 3)
        { "e33e347c179ebb14f0e5bfb5d21e8e49", "SLPS-00040" }, // Tekken (Japan)
    };

    private inline DiscIdOverride? find_disc_id_override (string checksum) {
        void *ret = Posix.bsearch (
            checksum,
            DISC_ID_OVERRIDES,
            DISC_ID_OVERRIDES.length,
            sizeof (DiscIdOverride),
            (a, b) => {
                var needle = (string) a;
                var override = (DiscIdOverride *) b;
                return strcmp (needle, override.checksum);
            }
        );

        if (ret == null)
            return null;

        return * ((DiscIdOverride *) ret);
    }

    public string? get_disc_id (string checksum) {
        var @override = find_disc_id_override (checksum);
        if (@override != null)
            return @override.disc_id;

        return null;
    }
}
