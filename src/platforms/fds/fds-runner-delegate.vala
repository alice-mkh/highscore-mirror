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

    public override Gtk.Widget? create_header_widget () {
        var fds_core = runner.core as Hs.FdsCore;

        var box = new Gtk.Box (HORIZONTAL, 6);

        var sides_box = new Gtk.Box (HORIZONTAL, 0);
        sides_box.add_css_class ("linked");
        sides_box.add_css_class ("disk-switcher");
        box.append (sides_box);

        uint n_sides = fds_core.get_n_sides ();

        if (n_sides > 1) {
            uint current_side = fds_core.get_side ();
            Gtk.ToggleButton first_button = null;

            for (uint i = 0; i < n_sides; i++) {
                var label = "";

                if (n_sides == 2)
                    label = i == 0 ? "A" : "B";
                else
                    label = "%u%s".printf ((i / 2) + 1, (i % 2 == 0) ? "A" : "B");

                var button = new Gtk.ToggleButton.with_label (label);

                if (i == 0)
                    first_button = button;
                else
                    button.group = first_button;

                if (i == current_side)
                    button.active = true;

                button.set_data ("side", i);

                button.notify["active"].connect (() => {
                    if (!button.active)
                        return;

                    uint side = button.get_data ("side");
                    fds_core.set_side (side);
                });

                sides_box.append (button);
            }
        }

        box.append (base.create_header_widget ());

        return box;
    }
}
