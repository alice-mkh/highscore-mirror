// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.WonderSwan.RunnerDelegate : Highscore.RunnerDelegate {
    public bool portrait { get; set; }

    construct {
        update_rotation (false);

        notify["portrait"].connect (() => {
            update_rotation (true);
        });
    }

    private void update_rotation (bool animate) {
        ScreenLayout layout;

        if (portrait)
            layout = new SingleLayout (0, 270_DEG);
        else
            layout = new SingleLayout (0);

        runner.set_screen_layout (layout, animate);
        runner.set_controller_type (
            0, portrait ? "wswan-portrait" : "wswan-landscape"
        );
    }

    public override async void save_state (KeyFile metadata) throws Error {
        metadata.set_boolean ("WonderSwan", "Portrait", portrait);
    }

    public override async void load_state (KeyFile metadata) throws Error {
        try {
            portrait = metadata.get_boolean ("WonderSwan", "Portrait");
        } catch (KeyFileError e) {
            portrait = false;
        }

        update_rotation (false);
    }

    public override Gtk.Widget? create_header_widget () {
        var button = new OrientationButton ();

        bind_property ("portrait", button, "portrait", SYNC_CREATE | BIDIRECTIONAL);

        return button;
    }
}
