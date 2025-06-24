// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlayStation.RunnerDelegate : Highscore.RunnerDelegate {
    private uint n_players;
    public AnalogMode analog_mode { get; set; }

    private Overrides.ControllerFlags controller_flags;
    private Hs.PlayStationDualShockMode ds_mode[Hs.PLAYSTATION_MAX_PLAYERS];

    private Settings settings;

    construct {
        settings = new GameSettings (runner.game).get_platform ("playstation");

        var manager = ControllerManager.get_instance ();

        manager.controller_changed.connect (controller_changed_cb);

        var metadata = runner.game.metadata as Metadata;

        controller_flags = Overrides.get_controllers (metadata.disc_id);

        for (uint player = 0; player < Hs.PLAYSTATION_MAX_PLAYERS; player++)
            ds_mode[player] = ANALOG;

        notify["analog-mode"].connect (() => {
            try_update_controllers.begin ();
        });

        AnalogMode.bind_settings (settings, "analog-mode", this, "analog-mode", DEFAULT);

        if (settings.get_user_value ("analog-mode") == null)
            settings.set_enum ("analog-mode", AnalogMode.AUTO);
    }

    ~RunnerDelegate () {
        var manager = ControllerManager.get_instance ();

        manager.controller_changed.disconnect (controller_changed_cb);
    }

    public override async void after_load () throws Error {
        var proxy = runner.get_platform_proxy (PLAYSTATION) as Proxy;

        n_players = yield proxy.get_players ();

        proxy.dualshock_mode_changed.connect (player => {
            dualshock_mode_changed_cb.begin (player);
        });

        for (uint player = 0; player < n_players; player++)
            runner.set_rumble_enabled (player, true);

        yield load_controllers_from_game ();

        yield try_update_controllers ();
    }

    public override async void after_reset (bool hard) throws Error {
        yield update_controllers ();
    }

    public override async void after_load_state (SnapshotPlatformMetadata? metadata) throws Error {
        yield try_update_controllers ();
    }

    public override uint get_n_players () {
        return n_players;
    }

    public override Gtk.Widget? create_header_widget (FullscreenView view) {
        var n_discs = runner.game.get_media ().length;
        if (n_discs < 2)
            return null;

        string[] discs = {};

        for (int i = 0; i < n_discs; i++)
            discs += _("Disc %u").printf (i + 1);

        var switcher = new MediaSwitcher (CD, _("Switch Disc"), discs);

        switcher.track_fullscreen (view);

        runner.bind_property (
            "current-media", switcher, "selected-media", SYNC_CREATE | BIDIRECTIONAL
        );

        return switcher;
    }

    public override OverlayMenuAddin? create_overlay_menu () {
        var n_discs = runner.game.get_media ().length;
        if (n_discs < 2)
            return null;

        string[] discs = {};

        for (int i = 0; i < n_discs; i++)
            discs += _("Disc %u").printf (i + 1);

        var switcher = new OverlayMenuMediaSwitcher ("psx", _("Switch Disc"), discs);

        runner.bind_property (
            "current-media", switcher, "selected-media", SYNC_CREATE | BIDIRECTIONAL
        );

        return switcher;
    }

    private async void load_controllers_from_game () throws Error {
        var proxy = runner.get_platform_proxy (PLAYSTATION) as Proxy;

        for (uint player = 0; player < n_players; player++) {
            ds_mode[player] = yield proxy.get_dualshock_mode (player);
            if (ds_mode[player] == ANALOG)
                runner.set_controller_type (player, "playstation-dualshock");
            else
                runner.set_controller_type (player, "playstation");
        }
    }

    private async void update_controllers () throws Error {
        for (uint player = 0; player < n_players; player++)
            yield update_controller_for_player (player);
    }

    private async void try_update_controllers () throws Error {
        for (uint player = 0; player < n_players; player++)
            yield try_update_controller_for_player (player);
    }

    private bool player_has_analog_sticks (uint player) {
        var manager = ControllerManager.get_instance ();

        var type = manager.get_controller_type (player);

        switch (type) {
            case NONE:
            case KEYBOARD:
                return false;
            case TOUCHSCREEN:
                return true;
            case GAMEPAD:
                var pad = manager.get_gamepad (player);
                assert (pad != null);
                return pad.gamepad_type.has_sticks;
            default:
                assert_not_reached ();
        }
    }

    private async void update_controller_for_player (uint player) throws Error {
        var proxy = runner.get_platform_proxy (PLAYSTATION) as Proxy;
        bool is_digital = DIGITAL in controller_flags;
        bool is_analog = ANALOG in controller_flags;
        bool is_dualshock = DUALSHOCK in controller_flags;

        if (is_digital && (is_dualshock || is_analog)) {
            // User-configurable
            switch (analog_mode) {
                case DIGITAL:
                    ds_mode[player] = DIGITAL;
                    break;
                case ANALOG:
                    ds_mode[player] = ANALOG;
                    break;
                case AUTO:
                    if (player_has_analog_sticks (player))
                        ds_mode[player] = ANALOG;
                    else
                        ds_mode[player] = DIGITAL;
                    break;
                default:
                    assert_not_reached ();
            }
        } else if (is_digital) {
            ds_mode[player] = DIGITAL;
        } else {
            ds_mode[player] = ANALOG;
        }

        // We don't know if the current game allows switching modes,
        // so make sure to check results
        if (!(yield proxy.set_dualshock_mode (player, ds_mode[player])))
            ds_mode[player] = yield proxy.get_dualshock_mode (player);

        if (ds_mode[player] == ANALOG)
            runner.set_controller_type (player, "playstation-dualshock");
        else
            runner.set_controller_type (player, "playstation");
    }

    // Check if the game misbehaves when changing controllers, and avoid updating controllers if so.
    private async void try_update_controller_for_player (uint player) throws Error {
        var metadata = runner.game.metadata as Metadata;
        var avoid_switching = Overrides.should_avoid_switching_controller (metadata.disc_id);

        if (avoid_switching)
            return;

        yield update_controller_for_player (player);
    }

    private void controller_changed_cb (uint player) {
        try_update_controller_for_player.begin (player);
    }

    private async void dualshock_mode_changed_cb (uint player) throws Error {
        var proxy = runner.get_platform_proxy (PLAYSTATION) as Proxy;
        var mode = yield proxy.get_dualshock_mode (player);

        if (mode == ds_mode[player])
            return;

        ds_mode[player] = mode;
        yield update_controller_for_player (player);
    }
}
