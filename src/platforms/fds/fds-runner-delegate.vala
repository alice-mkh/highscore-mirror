// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.FdsRunnerDelegate : NesRunnerDelegate {
    public override void setup () {
        var fds_core = runner.core as Hs.FdsCore;

        fds_core.get_fds_bios_path.connect (() => {
            var data_dir = Environment.get_user_data_dir ();
            var bios_path = Path.build_filename (data_dir, "highscore", "bios", "disksys.rom");
            var bios_file = File.new_for_path (bios_path);

            if (bios_file.query_exists ())
                return bios_file.get_path ();

            return "";
        });
    }
}
