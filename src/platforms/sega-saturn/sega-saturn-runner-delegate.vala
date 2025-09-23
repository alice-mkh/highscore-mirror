// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.SegaSaturn.RunnerDelegate : Highscore.RunnerDelegate {
    private uint n_players;
    private Settings settings;

    public AnalogMode analog_mode { get; set; }

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    construct {
        var manager = ControllerManager.get_instance ();

        manager.controller_changed.connect (controller_changed_cb);

        settings = new GameSettings (runner.game).get_platform ("sega-saturn");

        notify["analog-mode"].connect (() => {
            update_controllers.begin ();
        });

        AnalogMode.bind_settings (settings, "analog-mode", this, "analog-mode", DEFAULT);
    }

    ~RunnerDelegate () {
        var manager = ControllerManager.get_instance ();

        manager.controller_changed.disconnect (controller_changed_cb);
    }

    public override async void after_load () throws Error {
        var proxy = runner.get_platform_proxy (SEGA_SATURN) as Proxy;

        n_players = yield proxy.get_players ();

        yield update_controllers ();
    }

    public override async void after_reset (bool hard) throws Error {
        yield update_controllers ();
    }

    public override async void after_load_state (SnapshotPlatformMetadata? metadata) throws Error {
        yield update_controllers ();
    }

    private async void update_controller_for_player (uint player) throws Error {
        var proxy = runner.get_platform_proxy (SEGA_SATURN) as Proxy;
        var metadata = runner.game.metadata as Metadata;

        bool supports_3d_pad = metadata.supports_3d_control_pad ();

        if (supports_3d_pad) {
            var manager = ControllerManager.get_instance ();

            yield proxy.set_controller (player, @3D_CONTROL_PAD);

            Hs.SegaSaturn3DPadMode pad_mode;

            switch (analog_mode) {
                case DIGITAL:
                    pad_mode = DIGITAL;
                    break;
                case ANALOG:
                    pad_mode = ANALOG;
                    break;
                case AUTO:
                    if (manager.get_prefers_analog_sticks (player))
                        pad_mode = ANALOG;
                    else
                        pad_mode = DIGITAL;
                    break;
                default:
                    assert_not_reached ();
            }

            runner.input_buffer.modify_input_state (state => {
                state->saturn.pad_mode[player] = pad_mode;
            });

            runner.set_controller_type (
                player, (pad_mode == ANALOG) ? "sega-saturn-3d-pad" : "sega-saturn"
            );
        } else {
            yield proxy.set_controller (player, CONTROL_PAD);
            runner.set_controller_type (player, "sega-saturn");
        }
    }

    private async void update_controllers () throws Error {
        for (uint player = 0; player < n_players; player++)
            yield update_controller_for_player (player);
    }

    private void controller_changed_cb (uint player) {
        update_controller_for_player.begin (player);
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
}
