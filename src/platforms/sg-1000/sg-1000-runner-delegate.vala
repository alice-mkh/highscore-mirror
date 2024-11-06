// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Sg1000.RunnerDelegate : Highscore.RunnerDelegate {
    private uint n_players;

    public override async void after_load () throws Error {
        var proxy = runner.platform_proxy as Proxy;

        n_players = yield proxy.get_players ();
    }

    public override uint get_n_players () {
        return n_players;
    }

    public override Gtk.Widget? create_header_widget (FullscreenView view) {
        var pause_button = new Gtk.Button () {
            icon_name = "media-playback-pause-symbolic",
            tooltip_text = _("Pause"),
        };

        pause_button.clicked.connect (() => {
            var proxy = runner.platform_proxy as Proxy;
            proxy.press_pause.begin ();
        });

        return pause_button;
    }
}
