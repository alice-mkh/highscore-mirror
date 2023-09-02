// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.FdsRunnerDelegate : NesRunnerDelegate {
    private Gtk.Widget header_widget;
    private FdsDiskSwitcher disk_switcher;

    public override async void before_load () throws Error {
        yield base.before_load ();

        var fds_proxy = runner.addon_proxy as FdsProxy;

        var data_dir = Environment.get_user_data_dir ();
        var bios_path = Path.build_filename (data_dir, "highscore", "bios", "disksys.rom");
        var bios_file = File.new_for_path (bios_path);

        if (bios_file.query_exists ())
            yield fds_proxy.set_bios_path (bios_file.get_path ());

        disk_switcher = new FdsDiskSwitcher ();

        disk_switcher.notify["side"].connect (() => {
            fds_proxy.set_side.begin (disk_switcher.side);
        });
    }

    public override async void after_load () throws Error {
        yield base.after_load ();

        var fds_proxy = runner.addon_proxy as FdsProxy;

        disk_switcher.n_sides = yield fds_proxy.get_n_sides ();
    }

    public override async void after_reset () throws Error {
        yield base.after_reset ();

        disk_switcher.side = 0;
    }

    public override async void load_state (KeyFile metadata) throws Error {
        yield base.load_state (metadata);

        var fds_proxy = runner.addon_proxy as FdsProxy;

        disk_switcher.side = yield fds_proxy.get_side ();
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

