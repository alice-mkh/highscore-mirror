// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Nintendo64.Vulkan {
    private bool? lle_available = null;

    [CCode (cname = "highscore_nintendo_64_vulkan_check_lle_available")]
    private extern bool check_lle_available ();

    public bool get_lle_available () {
        if (lle_available == null)
            lle_available = check_lle_available ();

        return lle_available;
    }
}
