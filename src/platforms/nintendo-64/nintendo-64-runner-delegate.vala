// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.Nintendo64.RunnerDelegate : Highscore.RunnerDelegate {
    private Settings settings;

    public Hs.Nintendo64Pak pak1 { get; set; }
    public Hs.Nintendo64Pak pak2 { get; set; }
    public Hs.Nintendo64Pak pak3 { get; set; }
    public Hs.Nintendo64Pak pak4 { get; set; }

    construct {
        var manager = ControllerManager.get_instance ();

        manager.controller_changed.connect (controller_changed_cb);

        settings = new GameSettings (runner.game).get_platform ();

        var metadata = runner.game.metadata as Metadata;

        for (uint p = 0; p < metadata.players; p++) {
            var name = @"pak$(p + 1)";
            if (settings.get_user_value (name) == null) {
                var pak = Pak.get_auto_for_game (runner.game, p);
                settings.set_string (name, Pak.to_string (pak));
            }

            settings.bind_with_mapping (
                name, this, name, GET,
                (value, variant, user_data) => {
                    var str = variant.get_string ();
                    var pak = Pak.from_string (str);

                    value = (Hs.Nintendo64Pak) pak;

                    return true;
                },
                (value, variant_type, user_data) => {
                    var pak = (Hs.Nintendo64Pak) value.get_enum ();
                    return Pak.to_string (pak);
                },
                null, null
            );

            uint player = p;

            notify[name].connect (() => {
                controller_changed_cb (player);
            });
        }
    }

    ~RunnerDelegate () {
        var manager = ControllerManager.get_instance ();

        manager.controller_changed.disconnect (controller_changed_cb);
    }

    private void controller_changed_cb (uint player) {
        var metadata = runner.game.metadata as Metadata;

        if (player >= metadata.players)
            return;

        var manager = ControllerManager.get_instance ();

        var proxy = runner.platform_proxy as Proxy;
        var type = manager.get_controller_type (player);

        if (type == NONE) {
            proxy.set_controller.begin (player, false, NONE);
            runner.set_rumble_enabled (player, false);
        } else {
            var pak = get_pak (player);
            proxy.set_controller.begin (player, true, pak);
            runner.set_rumble_enabled (player, pak == RUMBLE_PAK);
        }
    }

    public override async void after_load () throws Error {
        var proxy = runner.platform_proxy as Proxy;
        var metadata = runner.game.metadata as Metadata;

        var manager = ControllerManager.get_instance ();

        for (uint p = 0; p < Hs.NINTENDO_64_MAX_PLAYERS; p++) {
            ControllerManager.ControllerType type;

            if (p < metadata.players)
                type = manager.get_controller_type (p);
            else
                type = NONE;

            if (type == NONE) {
                proxy.set_controller.begin (p, false, NONE);
                runner.set_rumble_enabled (p, false);
            } else {
                var pak = get_pak (p);
                proxy.set_controller.begin (p, true, pak);
                runner.set_rumble_enabled (p, pak == RUMBLE_PAK);
            }
        }
    }

    private Hs.Nintendo64Pak get_pak (uint player) {
        switch (player) {
            case 0:
                return pak1;
            case 1:
                return pak2;
            case 2:
                return pak3;
            case 3:
                return pak4;
            default:
                assert_not_reached ();
        }
    }
}
