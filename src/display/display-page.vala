// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/display/display-page.ui")]
public class Highscore.DisplayPage : Adw.NavigationPage, ScreenshotProvider {
    private const int AUTOSAVE_DELAY_MS = 5 * 60 * 1000;

    public signal void error ();

    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Gtk.Stack header_stack;
    [GtkChild]
    private unowned Revealer loading_revealer;
    [GtkChild]
    private unowned Revealer menu_revealer;
    [GtkChild]
    private unowned OverlayMenu overlay_menu;
    [GtkChild]
    private unowned NotificationArea notification_area;
    [GtkChild]
    private unowned FullscreenView fullscreen_view;
    [GtkChild]
    private unowned Gtk.Overlay main_overlay;
    [GtkChild]
    private unowned Adw.Bin platform_area;
    [GtkChild]
    private unowned Adw.ToolbarView error_view;
    [GtkChild]
    private unowned Gtk.MenuButton primary_menu_button;
    [GtkChild]
    private unowned Gtk.MenuButton secondary_menu_button;
    [GtkChild]
    private unowned Adw.MultiLayoutView multi_layout_view;
    [GtkChild]
    private unowned Adw.Bin snapshots_bin;

    public Game game { get; construct; }
    public bool standalone { get; construct; }

    public unowned Runner runner { get; private set; }
    public string window_title { get; private set; }
    public string subtitle { get; set; default = ""; }
    public bool fullscreen { get; set; }
    public bool compact { get; set; }
    public bool snapshots_open { get; set; }

    public bool initial_loading { get; private set; }
    public bool fully_shown { get; private set; }

    public int top_inset { get; set; }
    public int bottom_inset { get; set; }

    private GameView view;

    private SecondaryWindow? secondary_window;

    private Settings settings;
    private Binding fullscreen_binding;
    private Binding top_inset_binding;

    private uint inhibit_cookie;
    private Gtk.ApplicationInhibitFlags inhibit_flags;

    private SnapshotManager? snapshot_manager;

    private bool loading_snapshot;

    private uint unload_snapshots_idle_id;
    private uint save_timeout_cb_id;
    private uint show_controller_notification_id;

    private string? last_controller_id;
    private Runner.UsedFirmware[]? missing_firmware;
    private bool was_restarting;

    private Hs.CoreDescriptor? startup_core;
    private Platform? startup_platform;
    private Snapshot? startup_snapshot;
    private bool startup_load_state;

    private MobileScreenDetector? detector;
    private SnapshotList? snapshot_list;

    public DisplayPage (Game game, bool standalone) {
        Object (game: game, standalone: standalone);
    }

    construct {
        view = new GameView (game, false);
        main_overlay.child = view;

        view.toggle_fullscreen.connect (toggle_fullscreen_cb);

        bind_property ("top-inset",       view, "top-inset",       SYNC_CREATE);
        bind_property ("bottom-inset",    view, "bottom-inset",    SYNC_CREATE);
        bind_property ("initial-loading", view, "initial-loading", SYNC_CREATE);
        bind_property ("snapshots-open",  view, "snapshots-open",  SYNC_CREATE);
        bind_property ("fully-shown",     view, "fully-shown",     SYNC_CREATE);

        menu_revealer.bind_property ("reveal-child", view, "blurred", SYNC_CREATE);

        settings = new Settings ("app.drey.Highscore");

        settings.changed["pause-when-inactive"].connect (pause_when_inactive_changed_cb);
        settings.changed["autosave"].connect (autosave_changed_cb);

        notify["title"].connect (update_title);
        notify["subtitle"].connect (update_title);
        notify["initial-loading"].connect (notify_initial_loading_cb);

        var settings = new Settings ("app.drey.Highscore.state");

        fullscreen = settings.get_boolean (
            standalone ? "standalone-window-fullscreen" : "main-window-fullscreen"
        );

        notify["fullscreen"].connect (update_fullscreen);

        update_fullscreen ();

        initial_loading = true;

        game.bind_property ("title", this, "title", SYNC_CREATE);

        fullscreen_view.track_menu_button (primary_menu_button);
        fullscreen_view.track_menu_button (secondary_menu_button);

        notify["snapshots-open"].connect (notify_snapshots_open_cb);
        notify["compact"].connect (update_compact);

        update_compact ();
    }

    private void pause_when_inactive_changed_cb () {
        if (runner == null || !runner.running)
            return;

        if (get_is_active ())
            runner.resume.begin ();
        else
            runner.pause.begin ();
    }

    private void autosave_changed_cb () {
        if (runner == null || !runner.running)
            return;

        update_autosave ();
    }

    private void notify_initial_loading_cb () {
        if (initial_loading)
            loading_revealer.visible = true;

        header_stack.visible_child_name = initial_loading ? "loading" : "game";
        loading_revealer.reveal_child = initial_loading;
        update_actions ();
    }

    private void notify_snapshots_open_cb () {
        if (snapshots_open) {
            if (secondary_window != null)
                secondary_window.snapshots_open = true;

            update_active ();
            return;
        }

        if (!loading_snapshot) {
            view.clear_snapshot (false);

            if (secondary_window != null) {
                secondary_window.snapshots_open = false;
                secondary_window.clear_snapshot (false);
            }
        }

        Idle.add_once (grab_focus_idle_cb);

        update_active ();
    }

    private void grab_focus_idle_cb () {
        view.grab_focus ();
    }

    protected override void map () {
        base.map ();

        var window = get_root () as Gtk.Window;

        window.notify["is-active"].connect (update_active);
        window.notify["visible-dialog"].connect (update_active);

        action_set_enabled ("game.back", window is MainWindow);
    }

    protected override void unmap () {
        var window = get_root () as Gtk.Window;

        window.notify["is-active"].disconnect (update_active);
        window.notify["visible-dialog"].disconnect (update_active);

        base.unmap ();

        action_set_enabled ("game.back", false);
    }

    public override void showing () {
        var window = get_root () as Gtk.Window;

        fullscreen_binding = bind_property (
            "fullscreen", window,
            "fullscreened", SYNC_CREATE | BIDIRECTIONAL
        );

        detector = new MobileScreenDetector (window);
        detector.notify["state"].connect (detector_state_changed);

        detector_state_changed ();
    }

    private void detector_state_changed () {
        if (detector.state == PORTRAIT)
            fullscreen = false;
        else if (detector.state == LANDSCAPE)
            fullscreen = true;
    }

    public override void shown () {
        fully_shown = true;

        if (!initial_loading) {
            show_controller_notification ();
            update_active ();
            view.grab_focus ();
        }

        try {
            Library.get_instance ().update_last_played (game);
        } catch (Error e) {
            critical ("Failed to update last played: %s", e.message);
        }
    }

    public override void hiding () {
        var window = get_root () as Gtk.Window;

        fullscreen_binding.unbind ();
        fullscreen_binding = null;

        window.unfullscreen ();

        fully_shown = false;

        detector = null;
    }

    private void update_actions () {
        bool error = stack.visible_child_name == "error";
        bool has_quick_load = snapshot_manager != null && snapshot_manager.quick_load_snapshot != null;
        bool has_undo = snapshot_manager != null && snapshot_manager.undo_snapshot != null;
        bool undo_is_restart = false;

        if (has_undo)
            undo_is_restart = (snapshot_manager.undo_snapshot.reason == RESTART);

        action_set_enabled ("game.restart",           !initial_loading && !error);
        action_set_enabled ("game.quick-save",        !initial_loading && !error);
        action_set_enabled ("game.quick-load",        !initial_loading && !error && has_quick_load);
        action_set_enabled ("game.undo-load",         !initial_loading && !error && has_undo && !undo_is_restart);
        action_set_enabled ("game.undo-restart",      !initial_loading && !error && has_undo && undo_is_restart);
        action_set_enabled ("game.snapshots",         !initial_loading && !error);
        action_set_enabled ("game.screenshot",        !initial_loading && !error);
        action_set_enabled ("game.properties",        !initial_loading && !error);
        action_set_enabled ("game.toggle-fullscreen", !initial_loading && !error);
    }

    private void update_fullscreen () {
        var settings = new Settings ("app.drey.Highscore.state");
        settings.set_boolean (
            standalone ? "standalone-window-fullscreen" : "main-window-fullscreen",
            fullscreen
        );

        if (fullscreen) {
            if (top_inset_binding != null) {
                top_inset_binding.unbind ();
                top_inset_binding = null;
            }

            view.top_inset = 0;
            return;
        }

        if (top_inset_binding == null) {
            top_inset_binding = fullscreen_view.bind_property (
                "top-bar-height", this, "top-inset", SYNC_CREATE
            );
        }
    }

    private void set_page (string page) {
        if (page == "game") {
            stack.visible_child_name = "game";
            view.grab_focus ();
            can_pop = false;
        } else if (page == "error") {
            stack.visible_child_name = "error";
            can_pop = true;
            fullscreen = false;

            error ();
        }

        update_actions ();
    }

    private async void save_and_pop () {
        if (initial_loading && stack.visible_child_name == "game")
            return;

        yield save_and_close ();

        activate_action ("navigation.pop", null);
    }

    public async void quick_save () {
        var popup = new NotificationPopup (
            "info-outline-symbolic",
            _("Saving Snapshot"),
            null
        ) {
            loading = true,
            activatable = false,
            timeout = SHORT,
        };
        notification_area.add (popup);

        try {
            if (!snapshot_manager.scanned)
                yield snapshot_manager.scan ();
            yield snapshot_manager.save_snapshot (runner, this, QUICK_SAVE);
            yield snapshot_manager.trim (QUICK_SAVE);
            reset_autosave ();
        } catch (Error e) {
            DBusError.strip_remote_error (e);
            critical ("Failed to save state: %s", e.message);
            view.runner = null;
            runner = null;
            snapshot_manager = null;
        }

        popup.title = _("Snapshot Saved");
        popup.loading = false;
        popup.activatable = true;
    }

    public async void save_and_close () {
        if (runner == null) {
            update_secondary_window ();
            return;
        }

        fully_shown = false;

        update_active ();

        try {
            if (!snapshot_manager.scanned)
                yield snapshot_manager.scan ();
            var snapshot = yield snapshot_manager.save_snapshot (
                runner, this, CLOSE
            );
            yield snapshot_manager.trim (AUTOSAVES);
            view.show_snapshot (snapshot);
            yield runner.stop ();
            view.runner = null;
            runner = null;
            snapshot_manager = null;
            update_secondary_window ();
        } catch (Error e) {
            DBusError.strip_remote_error (e);
            critical ("Failed to save state and close: %s", e.message);
            view.runner = null;
            runner = null;
            snapshot_manager = null;
        }
    }

    private async void save_and_restart () {
        var popup = new NotificationPopup (
            "info-outline-symbolic",
            _("Restarting"),
            null
        ) {
            loading = true,
            activatable = false,
            timeout = SHORT,
        };
        notification_area.add (popup);

        try {
            stop_autosave ();
            if (!snapshot_manager.scanned)
                yield snapshot_manager.scan ();
            yield snapshot_manager.save_snapshot (
                runner, this, RESTART
            );
            yield snapshot_manager.trim (UNDO);
        } catch (Error e) {
            DBusError.strip_remote_error (e);
            critical ("Failed to save state and restart: %s", e.message);
        }

        var platform = game.get_effective_platform ();
        var core = CoreRegistry.get_instance ().get_core_for_platform (platform);

        was_restarting = true;

        if (yield should_switch_core (null)) {
            yield switch_core (core, platform, null);
        } else {
            try {
                yield runner.reset (true);
            } catch (Error e) {
                yield show_error_page (e);
                return;
            }
        }

        update_autosave ();

        view.grab_focus ();

        popup.title = _("Restarted");
        popup.loading = false;
        popup.activatable = true;
    }

    private async void auto_save () {
        try {
            if (!snapshot_manager.scanned)
                yield snapshot_manager.scan ();
            yield snapshot_manager.save_snapshot (runner, this, AUTOSAVE);
            yield snapshot_manager.trim (AUTOSAVES);
        } catch (Error e) {
            DBusError.strip_remote_error (e);
            critical ("Failed to save the game: %s", e.message);

            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Failed to save the game: %s"), e.message)
            );
        }
    }

    private async void undo () {
        var snapshot = snapshot_manager.undo_snapshot;
        if (snapshot == null)
            return;

        yield load (snapshot, null, false);

        snapshot_manager.undo_snapshot = null;
    }

    private async void load (Snapshot snapshot, SnapshotList? snapshot_list, bool save_first) {
        bool saved_undo = false;

        var popup = new NotificationPopup (
            "info-outline-symbolic",
            _("Loading Snapshot"),
            null
        ) {
            loading = true,
            activatable = false,
            timeout = SHORT,
        };
        notification_area.add (popup);

        if (save_first && (snapshot_list == null || !snapshot_list.has_just_saved ())) {
            try {
                yield snapshot_manager.save_snapshot (runner, this, LOAD);
                saved_undo = true;
            } catch (Error e) {
                DBusError.strip_remote_error (e);
                critical ("Failed to save before loading: %s", e.message);

                WidgetUtils.show_toast (this, new Adw.Toast.format (
                    _("Failed to save before loading: %s"), e.message)
                );
            }
        }

        loading_snapshot = true;

        if (snapshot_list != null)
            snapshot_list.close ();

        view.show_snapshot (snapshot);

        if (secondary_window != null)
            secondary_window.show_snapshot (snapshot);

        try {
            var snapshot_core = CoreRegistry.get_instance ().get_core (snapshot.core_name);

            assert (snapshot_core != null);

            if (yield should_switch_core (snapshot))
                yield switch_core (snapshot_core, snapshot.platform, snapshot);

            if (unlikely (!yield runner.load_snapshot (snapshot, true)))
                critical ("Trying to load invalid snapshot");
        } catch (Error e) {
            yield show_error_page (e);
            popup.dismissed ();
            return;
        }

        if (saved_undo) {
            try {
                yield snapshot_manager.trim (UNDO);
            } catch (Error e) {
                warning ("Failed to trim snapshots: %s", e.message);
            }
        }

        view.clear_snapshot (false);

        if (secondary_window != null)
            secondary_window.clear_snapshot (false);

        view.grab_focus ();

        loading_snapshot = false;

        popup.title = _("Snapshot Loaded");
        popup.loading = false;
        popup.activatable = true;
    }

    static construct {
        install_action (
            "game.back", null,
            (Gtk.WidgetActionActivateFunc) back_cb
        );

        install_action (
            "game.exit", null,
            (Gtk.WidgetActionActivateFunc) exit_cb
        );

        install_action (
            "game.restart", null,
            (Gtk.WidgetActionActivateFunc) restart_cb
        );

        install_action (
            "game.quick-save", null,
            (Gtk.WidgetActionActivateFunc) quick_save_cb
        );

        install_action (
            "game.quick-load", null,
            (Gtk.WidgetActionActivateFunc) quick_load_cb
        );

        install_action (
            "game.undo-load", null,
            (Gtk.WidgetActionActivateFunc) undo_cb
        );

        install_action (
            "game.undo-restart", null,
            (Gtk.WidgetActionActivateFunc) undo_cb
        );

        install_action (
            "game.snapshots", null,
            (Gtk.WidgetActionActivateFunc) show_snapshots
        );

        install_action (
            "game.show-controls", null,
            (Gtk.WidgetActionActivateFunc) show_controls_cb
        );

        install_action (
            "game.screenshot", null,
            (Gtk.WidgetActionActivateFunc) screenshot_cb
        );

        install_action (
            "game.properties", null,
            (Gtk.WidgetActionActivateFunc) properties_cb
        );

        install_action (
            "game.toggle-fullscreen", null,
            (Gtk.WidgetActionActivateFunc) toggle_fullscreen_cb
        );

        install_action (
            "game.install-firmware", null,
            (Gtk.WidgetActionActivateFunc) install_firmware_and_start
        );

        install_action (
            "game.start-after-poweroff", null,
            (Gtk.WidgetActionActivateFunc) start_after_poweroff_cb
        );

        install_action (
            "game.install-extension", "s",
            (Gtk.WidgetActionActivateFunc) install_extension_cb
        );

        typeof (FadeInSpinner).ensure ();
    }

    private void back_cb () {
        save_and_pop.begin ();
    }

    private void exit_cb () {
        if (standalone) {
            var root = get_root ();
            if (unlikely (root == null))
                return;

            assert (root is Gtk.Window);

            var window = root as Gtk.Window;
            window.close ();
            return;
        }

        save_and_pop.begin ();
    }

    private void restart_cb () {
        close_menu ();
        save_and_restart.begin ();
    }

    private void quick_save_cb () {
        close_menu ();
        quick_save.begin ();
    }

    private void quick_load_cb () {
        var snapshot = snapshot_manager.quick_load_snapshot;

        if (snapshot != null)
            load.begin (snapshot, null, true, close_menu);
    }

    private void undo_cb () {
        undo.begin (close_menu);
    }

    private void show_controls_cb () {
        show_controls (false);
    }

    private void screenshot_cb () {
        do_take_screenshot.begin ();
    }

    private void properties_cb () {
        new PropertiesDialog (game).present (this);
    }

    private void toggle_fullscreen_cb () {
        fullscreen = !fullscreen;
    }

    private void start_after_poweroff_cb () {
        set_page ("game");
        prepare_and_start.begin ();
    }

    private void install_extension_cb (string action_name, Variant? params) {
        show_extension.begin (params.get_string ());
    }

    private async void show_extension (string extension) {
        var root = get_root ();
        if (unlikely (root == null))
            return;

        assert (root is Gtk.Window);

        try {
            yield FlatpakUtils.show_extension (root as Gtk.Window, extension);
        } catch (Error e) {
            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Failed to launch URI: %s"), e.message
            ));
        }
    }

    private void update_secondary_window () {
        if (runner != null && runner.screen_set.secondary_layout != null) {
            if (secondary_window != null)
                return;

            secondary_window = new SecondaryWindow (this);

            secondary_window.notify["is-active"].connect (update_active);
            secondary_window.notify["visible-dialog"].connect (update_active);
            secondary_window.close_request.connect (secondary_window_close_request_cb);

            if (menu_revealer.reveal_child)
                secondary_window.open_menu ();
        } else {
            if (secondary_window == null)
                return;

            secondary_window.close ();
            secondary_window = null;
        }
    }

    private bool secondary_window_close_request_cb () {
        if (runner != null)
            runner.secondary_view_closed ();

        secondary_window = null;

        return Gdk.EVENT_PROPAGATE;
    }

    private async void show_error_page (Error e) {
        var remote = DBusError.get_remote_error (e);

        if (remote == "app.drey.Highscore.Error.MissingFirmware") {
            Runner.UsedFirmware[] firmware = {};

            try {
                firmware = yield runner.get_used_firmware ();
            } catch (Error error) {
                critical ("Failed to get used firmware: %s", error.message);
                firmware = {};
            }

            string description;

            if (unlikely (firmware.length == 0)) {
                warning ("The core has emitted a missing firmware error, but haven't actually checked it");
                description = _("Install firmware to run the game");
            } else if (firmware.length == 1) {
                description = _("Install %s to run the game").printf (
                    firmware[0].firmware.name
                );
            } else {
                string[] names = {};

                foreach (var f in firmware)
                    names += f.firmware.name;

                var joined = string.joinv (", ", names);
                description = _("Install the following firmware to run the game: %s").printf (joined);
            }

            missing_firmware = firmware;

            error_view.content = new ErrorPage () {
                icon_name = "preferences-firmware-symbolic",
                title = _("Missing Firmware"),
                description = description,
                has_button = true,
                button_label = _("Install _Firmware"),
                button_action = "game.install-firmware",
            };
        } else {
            DBusError.strip_remote_error (e);

            error_view.content = new ErrorPage () {
                title = _("Unable to run the game"),
                description = _("Failed to start the game: %s").printf (e.message),
            };

            was_restarting = false;
        }

        set_page ("error");
        try {
            yield runner.stop ();
        } catch (Error e2) {
            DBusError.strip_remote_error (e2);
            warning ("Failed to stop core: %s", e2.message);
        }
        view.runner = null;
        this.runner = null;
        snapshot_manager = null;
        update_secondary_window ();
    }

    private async void prepare_and_start () {
        yield prepare_game ();
        yield start_game ();
    }

    private async void prepare_full_and_start (bool load_game) {
        yield prepare_game_full (load_game);
        yield start_game ();
    }

    public async void prepare_game () {
        bool load_state = game.get_settings ().load_state_on_startup;

        yield prepare_game_full (load_state);
    }

    public async void prepare_game_full (bool load_state) {
        if (snapshot_manager == null) {
            snapshot_manager = new SnapshotManager (game);
            snapshot_manager.notify["quick-load-snapshot"].connect (update_actions);
            snapshot_manager.notify["undo-snapshot"].connect (update_actions);
        }

        Hs.CoreDescriptor? core = null;
        var snapshot = yield snapshot_manager.get_latest ();
        snapshot_manager.quick_load_snapshot = snapshot;
        Platform platform = game.platform;

        if (snapshot != null && snapshot.has_state () && snapshot.is_compatible ()) {
            platform = snapshot.platform;

            if (load_state)
                core = CoreRegistry.get_instance ().get_core (snapshot.core_name);
        } else {
            load_state = false;
        }

        if (core == null) {
            platform = game.get_effective_platform ();
            core = CoreRegistry.get_instance ().get_core_for_platform (platform);
        }

        if (load_state)
            view.show_snapshot (snapshot);

        startup_core = core;
        startup_platform = platform;
        startup_snapshot = snapshot;
        startup_load_state = load_state;
    }

    public async void start_game () {
        yield start_runner (
            startup_core, startup_platform, startup_snapshot, startup_load_state, true
        );

        startup_core = null;
        startup_platform = null;
        startup_snapshot = null;
        startup_load_state = false;

        try {
            yield snapshot_manager.trim (BOOT_ONLY);
        } catch (Error e) {
            warning ("Failed to trim snapshots: %s", e.message);
        }
    }

    private async bool should_switch_core (Snapshot? snapshot) {
        Platform platform;
        Hs.CoreDescriptor core;

        var core_registry = CoreRegistry.get_instance ();

        if (snapshot != null) {
            platform = snapshot.platform;
            core = core_registry.get_core (snapshot.core_name);
        } else {
            platform = game.get_effective_platform ();
            core = core_registry.get_core_for_platform (platform);
        }

        if (platform.platform != runner.platform.platform)
            return true;

        if (core != runner.core)
            return true;

        Runner.UsedFirmware[] runner_firmware;

        try {
            runner_firmware = yield runner.get_used_firmware ();
        } catch (Error error) {
            critical ("Failed to get used firmware: %s", error.message);
            runner_firmware = {};
        }

        if (snapshot != null) {
            foreach (var f in runner_firmware) {
                if (f.version != snapshot.firmware[f.firmware.nick])
                    return true;
            }
        } else {
            foreach (var f in runner_firmware) {
                if (f.version != f.firmware.get_current_version ())
                    return true;
            }
        }

        return false;
    }

    private async void switch_core (Hs.CoreDescriptor? core, Platform platform, Snapshot? initial_snapshot) {
        try {
            yield runner.stop ();
        } catch (Error e) {
            error_view.content = new ErrorPage () {
                title = _("Unable to stop core"),
                description = e.message,
            };
            set_page ("error");
            return;
        }

        runner = null;
        view.runner = null;

        if (initial_snapshot == null)
            view.clear ();

        var snapshot = initial_snapshot ?? yield snapshot_manager.get_latest ();

        yield start_runner (core, platform, snapshot, initial_snapshot != null, false);
    }

    private async void start_runner (
        Hs.CoreDescriptor? core,
        Platform platform,
        Snapshot? snapshot,
        bool load_state,
        bool first_time
    ) {
        if (unlikely (core == null)) {
            if (FlatpakUtils.is_flatpak ()) {
                var suggested_core = CoreRegistry.get_instance ().get_suggested_core (
                    platform
                );

                if (suggested_core != null && suggested_core.extension != null) {
                    error_view.content = new ErrorPage () {
                        icon_name = "application-x-addon-symbolic",
                        title = _("Missing Core"),
                        description = _("Install %s extension to run the game").printf (suggested_core.name),
                        has_button = true,
                        button_label = _("Install _Extension"),
                        button_action = "game.install-extension",
                        button_action_target = suggested_core.extension,
                    };

                    set_page ("error");
                    return;
                }
            }

            error_view.content = new ErrorPage () {
                icon_name = "application-x-addon-symbolic",
                title = _("Missing Core"),
                description = _("No %s core found").printf (platform.name),
            };

            set_page ("error");
            return;
        }

        var runner = new Runner (core, platform, game, snapshot, load_state);

        runner.stopped.connect (stopped_cb);
        runner.power_off.connect (power_off_cb);
        runner.home_pressed.connect (home_pressed_cb);
        runner.restart.connect (restart_cb);
        runner.quick_save.connect (quick_save_cb);
        runner.quick_load.connect (quick_load_cb);
        runner.undo.connect (undo_cb);
        runner.screenshot.connect (screenshot_cb);
        runner.show_toast.connect (show_toast_cb);
        runner.show_notification.connect (show_notification_cb);
        runner.screen_set.secondary_layout_changed.connect (secondary_layout_changed_cb);

        this.runner = runner;
        view.runner = runner;

        if (first_time)
            view.clear_snapshot (false);

        update_secondary_window ();

        if (secondary_window != null)
            secondary_window.present ();

        try {
            yield runner.start ();
        } catch (Error e) {
            yield show_error_page (e);
            return;
        }

        runner.controller_changed.connect (controller_changed_cb);

        if (first_time && load_state) {
            try {
                if (unlikely (!yield runner.load_snapshot (snapshot, false)))
                    yield runner.reset (true);
            } catch (Error e) {
                DBusError.strip_remote_error (e);
                critical ("Failed to load snapshot: %s", e.message);

                WidgetUtils.show_toast (this, new Adw.Toast.format (
                    _("Failed to load snapshot: %s"), e.message)
                );

                try {
                    yield runner.reset (true);
                } catch (Error e) {
                    yield show_error_page (e);
                    return;
                }
            }
        }

        try {
            if (!fully_shown || (settings.get_boolean ("pause-when-inactive") && !get_is_active ()))
                yield runner.pause ();
        } catch (Error e) {
            DBusError.strip_remote_error (e);
            critical ("Failed to pause the game: %s", e.message);
        }

        platform_area.child = runner.create_header_widget (fullscreen_view);
        platform_area.visible = platform_area.child != null;

        runner.notify["paused"].connect (update_paused);
        runner.notify["view-name"].connect (update_subtitle);

        update_paused ();

        initial_loading = false;

        show_controller_notification ();

        inhibit (LOGOUT);

        update_autosave ();
        update_actions ();

        view.grab_focus ();
    }

    private void stopped_cb (string? error) {
        uninhibit (LOGOUT);

        stop_autosave ();

        view.runner = null;
        this.runner = null;

        last_controller_id = null;

        if (likely (error == null))
            return;

        error_view.content = new ErrorPage () {
            title = _("Game Crashed"),
            description = error,
        };

        set_page ("error");
    }

    private void power_off_cb () {
        power_off.begin ();
    }

    private void home_pressed_cb () {
        overlay_menu.setup_menu ();
        show_overlay_menu ();
    }

    private void show_toast_cb (Adw.Toast toast) {
        WidgetUtils.show_toast (this, toast);
    }

    private void show_notification_cb (NotificationPopup popup) {
        notification_area.add (popup);
    }

    private void secondary_layout_changed_cb () {
        update_secondary_window ();

        if (secondary_window != null)
            secondary_window.present ();
    }

    private void controller_changed_cb () {
        if (show_controller_notification_id > 0)
            Source.remove (show_controller_notification_id);

        show_controller_notification_id = Idle.add_once (controller_changed_idle_cb);
    }

    private void controller_changed_idle_cb () {
        show_controller_notification ();
        show_controller_notification_id = 0;
    }

    private async void power_off () {
        try {
            yield snapshot_manager.save_snapshot (
                runner, this, POWER_OFF
            );
            yield runner.stop ();
        } catch (Error e) {
            DBusError.strip_remote_error (e);
            critical ("Failed to save data and stop: %s", e.message);

            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Failed to save data and stop: %s"), e.message)
            );
        }

        error_view.content = new ErrorPage () {
            icon_name = "system-shutdown-symbolic",
            title = _("Game Powered Off"),
            description = _("Press Restart to continue"),
            has_button = true,
            button_label = _("Restart"),
            button_action = "game.start-after-poweroff",
        };

        set_page ("error");

        if (secondary_window != null) {
            secondary_window.close ();
            secondary_window = null;
        }
    }

    private void update_active () {
        if (runner == null || !runner.running)
            return;

        if (get_is_active ())
            runner.resume.begin ();
        else
            runner.pause.begin ();
    }

    private bool get_is_active () {
        assert (get_root () is Adw.ApplicationWindow);

        if (!fully_shown)
            return false;

        if (snapshots_open || menu_revealer.reveal_child)
            return false;

        if (!settings.get_boolean ("pause-when-inactive"))
            return true;

        var root = get_root () as Adw.ApplicationWindow;

        bool has_dialog = root.visible_dialog != null;
        bool is_active = root.is_active;

        if (secondary_window != null) {
            is_active |= secondary_window.is_active;
            has_dialog |= secondary_window.visible_dialog != null;
        }

        return is_active && !has_dialog;
    }

    private void update_paused () {
        if (runner == null || runner.paused)
            uninhibit (IDLE | SUSPEND);
        else
            inhibit (IDLE | SUSPEND);

        update_autosave ();
    }

    private void update_subtitle () {
        if (runner == null)
            return;

        subtitle = runner.view_name ?? "";
    }

    private void update_title () {
        if (subtitle == null || subtitle == "")
            window_title = title;
        else
            window_title = _("%s (%s)").printf (title, subtitle);
    }

    [GtkCallback]
    private void spinner_revealed_cb () {
        if (!loading_revealer.child_revealed)
            loading_revealer.visible = false;
    }

    [GtkCallback]
    private void menu_revealed_cb () {
        if (!menu_revealer.child_revealed)
            overlay_menu.clear ();
    }

    private void inhibit (Gtk.ApplicationInhibitFlags flags) {
        set_inhibit_flags (inhibit_flags | flags);
    }

    private void uninhibit (Gtk.ApplicationInhibitFlags flags) {
        set_inhibit_flags (inhibit_flags & ~flags);
    }

    private void set_inhibit_flags (Gtk.ApplicationInhibitFlags new_flags) {
        if (new_flags == inhibit_flags)
            return;

        var window = get_root () as Gtk.Window;
        var app = window.application;

        uint new_cookie = app.inhibit (
            window, new_flags,
            /* Translators: This is displayed if the user tries to log out,
             * shutdown, or reboot while a game is running, %s is the game's
             * title */
            _("Playing %s").printf (game.title)
        );

        if (inhibit_cookie != 0)
            app.uninhibit (inhibit_cookie);

        inhibit_cookie = new_cookie;
        inhibit_flags = new_flags;
    }

    private void show_snapshots () {
        snapshot_list = new SnapshotList (snapshot_manager, this, runner);

        bind_property ("compact", snapshot_list, "compact", SYNC_CREATE);

        snapshot_list.preview.connect (snapshot_list_preview_cb);
        snapshot_list.load.connect (snapshot_list_load_cb);
        snapshot_list.close.connect (snapshot_list_close_cb);
        snapshot_list.unmap.connect (snapshot_list_unmap_cb);

        snapshots_bin.child = snapshot_list;
        snapshots_open = true;

        snapshot_list.load_snapshots.begin ();

        snapshot_list.grab_focus ();
    }

    private void snapshot_list_preview_cb (Snapshot? snapshot) {
        if (loading_snapshot)
            return;

        if (snapshot != null) {
            view.show_snapshot (snapshot);

            if (secondary_window != null)
                secondary_window.show_snapshot (snapshot);
        } else {
            view.clear_snapshot (true);

            if (secondary_window != null)
                secondary_window.clear_snapshot (true);
        }
    }

    private void snapshot_list_load_cb (Snapshot snapshot) {
        load.begin (snapshot, snapshot_list, true);
        snapshot_manager.quick_load_snapshot = snapshot;
    }

    private void snapshot_list_close_cb () {
        snapshots_open = false;
    }

    private void snapshot_list_unmap_cb () {
        if (unload_snapshots_idle_id > 0)
            Source.remove (unload_snapshots_idle_id);

        unload_snapshots_idle_id = Idle.add_once (snapshot_list_unmap_idle_cb);
    }

    private void snapshot_list_unmap_idle_cb () {
        unload_snapshots_idle_id = 0;

        snapshots_bin.child = null;
        snapshot_list = null;
    }

    private void show_controls (bool startup) {
        overlay_menu.setup_controls (startup);
        show_overlay_menu ();
    }

    private void show_overlay_menu () {
        menu_revealer.reveal_child = true;
        overlay_menu.remove_css_class ("closed");

        update_active ();
        overlay_menu.grab_focus ();

        if (secondary_window != null)
            secondary_window.open_menu ();
    }

    private void update_compact () {
        if (snapshots_open && unload_snapshots_idle_id > 0) {
            Source.remove (unload_snapshots_idle_id);
            unload_snapshots_idle_id = 0;
        }

        multi_layout_view.layout_name = compact ? "narrow" : "wide";
    }

    private void update_autosave () {
        bool enable_autosave = runner != null && runner.running &&
                               !snapshots_open && settings.get_boolean ("autosave");

        if (enable_autosave == (save_timeout_cb_id > 0))
            return;

        if (enable_autosave) {
            save_timeout_cb_id = Timeout.add (
                AUTOSAVE_DELAY_MS, save_timeout_cb
            );
        } else {
            stop_autosave ();
        }
    }

    private bool save_timeout_cb () {
        if (runner == null || !runner.running) {
            save_timeout_cb_id = 0;
            return Source.REMOVE;
        }

        auto_save.begin ();

        if (runner.paused) {
            save_timeout_cb_id = 0;
            return Source.REMOVE;
        }

        return Source.CONTINUE;
    }

    private void stop_autosave () {
        if (save_timeout_cb_id > 0) {
            Source.remove (save_timeout_cb_id);
            save_timeout_cb_id = 0;
        }
    }

    private inline void reset_autosave () {
        stop_autosave ();
        update_autosave ();
    }

    private void close_menu () {
        overlay_menu.add_css_class ("closed");

        menu_revealer.reveal_child = false;

        update_active ();

        view.grab_focus ();

        if (secondary_window != null)
            secondary_window.close_menu ();
    }

    [GtkCallback]
    private void menu_resume_cb () {
        close_menu ();
    }

    public unowned OverlayMenu get_overlay_menu () {
        return overlay_menu;
    }

    private void show_controller_notification () {
        if (!fully_shown)
            return;

        var manager = InputDeviceManager.get_instance ();

        if (manager.touch_enabled) {
            for (uint i = 0; i < runner.get_n_players (); i++) {
                if (manager.get_device_type (i) == TOUCHSCREEN)
                    return;
            }
        }

        var controller = runner.get_controller (0);

        if (last_controller_id == controller?.id)
            return;

        var popup = new NotificationPopup (
            controller.icon_name,
            controller.name,
            _("Click to view controls")
        );
        popup.clicked.connect (controls_popup_clicked_cb);
        notification_area.add (popup);

        last_controller_id = controller?.id;
    }

    private void controls_popup_clicked_cb () {
        show_controls (true);
    }

    private async void open_screenshot (File screenshot) {
        var launcher = new Gtk.FileLauncher (screenshot) {
            always_ask = false,
        };

        var root = get_root () as Gtk.Window;

        try {
            yield launcher.launch (root, null);
        } catch (Error e) {
            if (e.matches (Gtk.DialogError.quark (), Gtk.DialogError.CANCELLED) ||
                e.matches (Gtk.DialogError.quark (), Gtk.DialogError.DISMISSED)) {
                return;
            }

            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Failed to open screenshot: %s"), e.message)
            );
        }
    }

    public Gdk.Texture? get_raw_texture (int which) {
        return view.get_raw_texture (which);
    }

    public Gsk.RenderNode? take_screenshot (ScreenshotType type) {
        return view.take_screenshot (type);
    }

    public string? get_screenshot_name () {
        if (secondary_window == null)
            return null;

        return runner.view_name;
    }

    private async void do_take_screenshot () {
        try {
            var screenshot = new Screenshot (game, FILTERED);

            screenshot.add_provider (this);

            if (secondary_window != null)
                screenshot.add_provider (secondary_window);

            screenshot.capture ();

            var popup = new NotificationPopup (
                "screenshot-symbolic", _("Saving Screenshot"), null
            ) {
                loading = true,
                activatable = false,
            };
            notification_area.add (popup);

            var file = yield screenshot.save ();

            popup.set_data<File> ("screenshot-file", file);

            popup.clicked.connect (screenshot_popup_clicked_cb);
            popup.loading = false;
            popup.activatable = true;
            popup.title = _("Screenshot Saved");
            popup.description = _("Click to open");
        } catch (Error e) {
            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Failed to save screenshot: %s"),
                e.message
            ));
        }
    }

    private void screenshot_popup_clicked_cb (NotificationPopup popup) {
        var file = popup.steal_data<File> ("screenshot-file");

        open_screenshot.begin (file);
    }

    private void install_firmware_and_start () {
        var dialog = new PreferencesDialog ();
        dialog.show_page ("firmware");
        dialog.present (this);
        dialog.closed.connect (install_firmware_dialog_closed_cb);
    }

    private void install_firmware_dialog_closed_cb () {
        try {
            foreach (var f in missing_firmware)
                f.firmware.check ();
        } catch (Error e) {
            // Firmware is still missing
            return;
        }

        set_page ("game");

        if (was_restarting)
            prepare_full_and_start.begin (true);
        else
            prepare_and_start.begin ();

        was_restarting = false;
        missing_firmware = null;
    }

    public Graphene.Rect? get_display_bounds () {
        return view.get_display_bounds ();
    }
}
