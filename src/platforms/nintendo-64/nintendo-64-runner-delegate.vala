// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Nintendo64.RunnerDelegate : Highscore.RunnerDelegate {
    construct {
        var manager = ControllerManager.get_instance ();

        manager.controller_changed.connect (controller_changed_cb);
    }

    ~RunnerDelegate () {
        var manager = ControllerManager.get_instance ();

        manager.controller_changed.disconnect (controller_changed_cb);
    }

    private void controller_changed_cb (uint player) {
        if (player >= Hs.NINTENDO_64_MAX_PLAYERS)
            return;

        var manager = ControllerManager.get_instance ();

        var proxy = runner.platform_proxy as Proxy;
        var type = manager.get_controller_type (player);

        proxy.set_controller_present.begin (player, type != NONE);
    }

    public override async void after_load () throws Error {
        var proxy = runner.platform_proxy as Proxy;

        var manager = ControllerManager.get_instance ();

        for (uint p = 0; p < Hs.NINTENDO_64_MAX_PLAYERS; p++) {
            var type = manager.get_controller_type (p);

            yield proxy.set_controller_present (p, type != NONE);
        }
    }
}
