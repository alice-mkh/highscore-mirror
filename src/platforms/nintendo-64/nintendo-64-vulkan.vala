// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Nintendo64.Vulkan {
    internal enum LLESupport {
        RECOMMENDED,
        SUPPORTED,
        NOT_SUPPORTED,
    }

    private LLESupport? lle_support = null;

    [CCode (cname = "highscore_nintendo_64_vulkan_check_lle_support")]
    private extern LLESupport check_lle_support ();

    internal LLESupport get_lle_support () {
        if (unlikely (lle_support == null))
            lle_support = check_lle_support ();

        return lle_support;
    }
}
