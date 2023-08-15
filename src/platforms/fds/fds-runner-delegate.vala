// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.FdsRunnerDelegate : NesRunnerDelegate {
    private Gtk.Widget header_widget;
    private FdsDiskSwitcher disk_switcher;

    construct {
        disk_switcher = new FdsDiskSwitcher ();

        disk_switcher.notify["side"].connect (() => {
            var fds_core = runner.core as Hs.FdsCore;

            fds_core.set_side (disk_switcher.side);
        });
    }

    public override void setup () {
        base.setup ();

        var fds_core = runner.core as Hs.FdsCore;

        var data_dir = Environment.get_user_data_dir ();
        var bios_path = Path.build_filename (data_dir, "highscore", "bios", "disksys.rom");
        var bios_file = File.new_for_path (bios_path);

        if (bios_file.query_exists ())
            fds_core.set_bios_path (bios_file.get_path ());
    }

    public override void start () {
        base.start ();

        var fds_core = runner.core as Hs.FdsCore;

        disk_switcher.n_sides = fds_core.get_n_sides ();
    }

    public override void after_reset () {
        base.after_reset ();

        disk_switcher.side = 0;
    }

    public override void load_state (KeyFile metadata) throws Error {
        base.load_state (metadata);

        var fds_core = runner.core as Hs.FdsCore;

        disk_switcher.side = fds_core.get_side ();
    }

    public override Gtk.Widget? get_header_widget () {
        if (header_widget == null) {
            var box = new Gtk.Box (HORIZONTAL, 6);

            box.append (disk_switcher);
            box.append (base.get_header_widget ());

            header_widget = box;
        }

        return header_widget;
    }
}
