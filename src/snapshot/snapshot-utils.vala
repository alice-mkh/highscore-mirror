// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.SnapshotUtils {
    internal File get_save_dir () {
        var data_dir = Environment.get_user_data_dir ();

        return File.new_build_filename (data_dir, "highscore", "saves");
    }
}
