// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.NintendoDs.RunnerDelegate : Highscore.RunnerDelegate {
    public LayoutMode layout_mode { get; set; }
    public bool screen_gap { get; set; }
    public bool flipped { get; set; }
    public bool bottom_screen_left { get; set; }
    public bool show_bottom_screen { get; set; }

    public bool mic_active { get; set; }
    public bool lid_closed { get; set; }

    public LayoutMode last_layout_mode = VERTICAL;

    private Settings settings;

    private bool explicit_lid_sync;

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    construct {
        notify["layout-mode"].connect (() => {
            update_view_names ();

            if (layout_mode != SEPARATE_WINDOWS)
                last_layout_mode = layout_mode;

            update_controller ();
        });
        notify["show-bottom-screen"].connect (update_view_names);

        notify["mic-active"].connect (() => {
            runner.input_buffer.modify_input_state (state => {
                state->nintendo_ds.mic_active = mic_active;
            });
        });

        notify["lid-closed"].connect (() => {
            if (explicit_lid_sync)
                return;

            sync_lid_closed.begin ();
        });

        settings = runner.game.get_settings ().get_platform (NINTENDO_DS);

        LayoutMode.bind_settings (
            settings, "layout-mode", this, "layout-mode", DEFAULT
        );

        settings.bind ("screen-gap",         this, "screen-gap",         DEFAULT);
        settings.bind ("flipped",            this, "flipped",            DEFAULT);
        settings.bind ("bottom-screen-left", this, "bottom-screen-left", DEFAULT);
        settings.bind ("show-bottom-screen", this, "show-bottom-screen", DEFAULT);
    }

    private void update_controller () {
        if (!runner.running)
            return;

        runner.set_control_enabled (0, "swap-screens", layout_mode != VERTICAL);
    }

    private void update_view_names () {
        string name, secondary_name;

        if (layout_mode == SEPARATE_WINDOWS) {
            name = show_bottom_screen ? _("Bottom Screen") : _("Top Screen");
            secondary_name = show_bottom_screen ? _("Top Screen") : _("Bottom Screen");
        } else {
            name = secondary_name = "";
        }

        runner.view_name = name;
        runner.secondary_view_name = secondary_name;
    }

    private async void sync_lid_closed () throws Error {
        if (!runner.running)
            return;

        var proxy = runner.get_platform_proxy (NINTENDO_DS) as Proxy;

        yield proxy.set_lid_closed (lid_closed);
    }

    public override async void after_load () throws Error {
        yield sync_lid_closed ();

        update_controller ();
    }

    public override async void after_reset (bool hard) throws Error {
        yield set_lid_closed_async (false);
    }

    public override async void before_load_state (SnapshotPlatformMetadata? metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        yield set_lid_closed_async (platform_metadata.lid_closed);
    }

    public override async void save_state (SnapshotPlatformMetadata metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        platform_metadata.lid_closed = lid_closed;
    }

    private async void set_lid_closed_async (bool closed) throws Error {
        explicit_lid_sync = true;
        lid_closed = closed;
        explicit_lid_sync = false;

        yield sync_lid_closed ();
    }

    public override void secondary_view_closed () {
        if (layout_mode == SEPARATE_WINDOWS)
            layout_mode = last_layout_mode;
    }

    public override Gtk.Widget? create_header_widget (FullscreenView view) {
        var switcher = new LayoutSwitcher ();

        switcher.track_fullscreen (view);

        bind_property (
            "layout-mode", switcher, "layout-mode", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "screen-gap", switcher, "screen-gap", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "flipped", switcher, "flipped", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "bottom-screen-left", switcher, "bottom-screen-left", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "show-bottom-screen", switcher, "show-bottom-screen", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "lid-closed", switcher, "lid-closed", SYNC_CREATE | BIDIRECTIONAL
        );

        return switcher;
    }

    public override OverlayMenuAddin? create_overlay_menu () {
        var menu = new OverlayMenu ();

        bind_property (
            "layout-mode", menu, "layout-mode", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "screen-gap", menu, "screen-gap", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "flipped", menu, "flipped", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "bottom-screen-left", menu, "bottom-screen-left", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "show-bottom-screen", menu, "show-bottom-screen", SYNC_CREATE | BIDIRECTIONAL
        );
        bind_property (
            "lid-closed", menu, "lid-closed", SYNC_CREATE | BIDIRECTIONAL
        );

        return menu;
    }

    public void swap_screens () {
        if (layout_mode == BOOK)
            flipped = !flipped;

        if (layout_mode == SIDE_BY_SIDE)
            bottom_screen_left = !bottom_screen_left;

        if (layout_mode == SINGLE_SCREEN || layout_mode == SEPARATE_WINDOWS)
            show_bottom_screen = !show_bottom_screen;
    }

    public override void placeholder_activated () {
        lid_closed = false;
    }
}
