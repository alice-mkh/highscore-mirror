// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.LicenseUtils {
    private struct LicenseInfo {
        Gtk.License license;
        string name;
        string url;
        string spdx_id;
    }

    private const LicenseInfo[] LICENSE_INFO = {
        {
            GPL_2_0,
            N_("GNU General Public License, version 2 or later"),
            "https://www.gnu.org/licenses/old-licenses/gpl-2.0.html",
            "GPL-2.0-or-later"
        },
        {
            GPL_3_0,
            N_("GNU General Public License, version 3 or later"),
            "https://www.gnu.org/licenses/gpl-3.0.html",
            "GPL-3.0-or-later"
        },
        {
            LGPL_2_1,
            N_("GNU Lesser General Public License, version 2.1 or later"),
            "https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html",
            "LGPL-2.1-or-later"
        },
        {
            LGPL_3_0,
            N_("GNU Lesser General Public License, version 3 or later"),
            "https://www.gnu.org/licenses/lgpl-3.0.html",
            "LGPL-3.0-or-later"
        },
        {
            BSD,
            N_("BSD 2-Clause License"),
            "https://opensource.org/licenses/bsd-license.php",
            "BSD-2-Clause"
        },
        {
            MIT_X11,
            N_("The MIT License (MIT)"),
            "https://opensource.org/licenses/mit-license.php",
            "MIT"
        },
        {
            ARTISTIC,
            N_("Artistic License 2.0"),
            "https://opensource.org/licenses/artistic-license-2.0.php",
            "Artistic-2.0"
        },
        {
            GPL_2_0_ONLY,
            N_("GNU General Public License, version 2 only"),
            "https://www.gnu.org/licenses/old-licenses/gpl-2.0.html",
            "GPL-2.0-only"
        },
        {
            GPL_3_0_ONLY,
            N_("GNU General Public License, version 3 only"),
            "https://www.gnu.org/licenses/gpl-3.0.html",
            "GPL-3.0-only"
        },
        {
            LGPL_2_1_ONLY,
            N_("GNU Lesser General Public License, version 2.1 only"),
            "https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html",
            "LGPL-2.1-only"
        },
        {
            LGPL_3_0_ONLY,
            N_("GNU Lesser General Public License, version 3 only"),
            "https://www.gnu.org/licenses/lgpl-3.0.html",
            "LGPL-3.0-only"
        },
        {
            AGPL_3_0,
            N_("GNU Affero General Public License, version 3 or later"),
            "https://www.gnu.org/licenses/agpl-3.0.html",
            "AGPL-3.0-or-later"
        },
        {
            AGPL_3_0_ONLY,
            N_("GNU Affero General Public License, version 3 only"),
            "https://www.gnu.org/licenses/agpl-3.0.html",
            "AGPL-3.0-only"
        },
        {
            BSD_3,
            N_("BSD 3-Clause License"),
            "https://opensource.org/licenses/BSD-3-Clause",
            "BSD-3-Clause"
        },
        {
            APACHE_2_0,
            N_("Apache License, Version 2.0"),
            "https://opensource.org/licenses/Apache-2.0",
            "Apache-2.0"
        },
        {
            MPL_2_0,
            N_("Mozilla Public License 2.0"),
            "https://opensource.org/licenses/MPL-2.0",
            "MPL-2.0"
        },
        {
            @0BSD,
            N_("BSD Zero-Clause License"),
            "https://opensource.org/license/0bsd",
            "0BSD"
        },
    };

    public Gtk.License spdx_to_license (string spdx) {
        foreach (var info in LICENSE_INFO) {
            if (spdx == info.spdx_id)
                return info.license;
        }

        warning ("Unknown license: %s", spdx);
        return UNKNOWN;
    }

    public string? get_blurb (Gtk.License license) {
        if (license == UNKNOWN || license == CUSTOM)
            return null;

        LicenseInfo? info = null;

        foreach (var i in LICENSE_INFO) {
            if (i.license == license) {
                info = i;
                break;
            }
        }

        if (info == null)
            return null;

        return _("This software comes with absolutely no warranty. See the <a href=\"%s\">%s</a> for details.").printf (
            info.url, info.name
        );
    }

    // Merge paragraphs into line
    public string format_license (string license) {
        var lines = license.split ("\n");
        var result = new StringBuilder ();

        for (int i = 0; i < lines.length; i++) {
            result.append (lines[i].strip ());

            if (lines[i].has_suffix ("  ")) {
                result.append_c ('\n');
                continue;
            }

            if (lines[i] == "") {
                result.append ("\n\n");
                continue;
            }

            result.append_c (' ');
        }

        return result.free_and_steal ().strip ();
    }
}
