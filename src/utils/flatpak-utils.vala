// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.FlatpakUtils {
    public bool is_flatpak () {
        var file = File.new_for_path ("/.flatpak-info");

        return file.query_exists (null);
    }
}
