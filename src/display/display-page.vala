// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/display/display-page.ui")]
public class Highscore.DisplayPage : Adw.NavigationPage, ScreenshotProvider {
    private const int AUTOSAVE_DELAY_MS = 5 * 60 * 1000;

    public signal void error ();
    public signal void add_toast (Adw.Toast toast);

    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Gtk.Stack header_stack;
    [GtkChild]
    private unowned Gtk.Revealer loading_revealer;
    [GtkChild]
    private unowned Gtk.Revealer menu_revealer;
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
    private unowned ErrorPage error_page;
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
    public string subtitle { get; set; }
    public bool fullscreen { get; set; }
    public bool compact { get; set; }
    public bool snapshots_open { get; set; }

    public bool loading { get; set; }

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

    private string? last_controller_type;
    private Firmware[]? missing_firmware;
    private bool was_restarting;

    public DisplayPage (Game game, bool standalone) {
        Object (game: game, standalone: standalone);
    }

    construct {
        view = new GameView (game, false);
        main_overlay.child = view;

        view.bind_property ("top-inset",    loading_revealer, "margin-top",    SYNC_CREATE);
        view.bind_property ("bottom-inset", loading_revealer, "margin-bottom", SYNC_CREATE);

        view.bind_property ("top-inset",    menu_revealer, "margin-top",    SYNC_CREATE);
        view.bind_property ("bottom-inset", menu_revealer, "margin-bottom", SYNC_CREATE);

        settings = new Settings ("app.drey.Highscore");

        settings.changed["pause-when-inactive"].connect (() => {
            if (runner == null || !runner.running)
                return;

            if (get_is_active ())
                runner.resume.begin ();
            else
                runner.pause.begin ();
        });
        settings.changed["autosave"].connect (() => {
            if (runner == null || !runner.running)
                return;

            update_autosave ();
        });

        notify["title"].connect (update_title);
        notify["subtitle"].connect (update_title);
        notify["loading"].connect (() => {
            if (loading)
                loading_revealer.visible = true;

            header_stack.visible_child_name = loading ? "loading" : "game";
            loading_revealer.reveal_child = loading;
            update_actions ();
        });

        var settings = new Settings ("app.drey.Highscore.state");

        fullscreen = settings.get_boolean (
            standalone ? "standalone-window-fullscreen" : "main-window-fullscreen"
        );

        notify["fullscreen"].connect (update_fullscreen);

        update_fullscreen ();

        loading = true;

        game.bind_property ("title", this, "title", SYNC_CREATE);

        fullscreen_view.track_menu_button (primary_menu_button);
        fullscreen_view.track_menu_button (secondary_menu_button);

        notify["snapshots-open"].connect (() => {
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

            Idle.add_once (() => view.grab_focus ());

            update_active ();
        });

        notify["compact"].connect (update_compact);

        update_compact ();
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
    }

    public override void hiding () {
        var window = get_root () as Gtk.Window;

        fullscreen_binding.unbind ();
        fullscreen_binding = null;

        window.unfullscreen ();
    }

    private void update_actions () {
        bool error = stack.visible_child_name == "error";
        bool has_quick_load = snapshot_manager != null && snapshot_manager.quick_load_snapshot != null;

        action_set_enabled ("game.restart",    !loading && !error);
        action_set_enabled ("game.quick-save", !loading && !error);
        action_set_enabled ("game.quick-load", !loading && !error && has_quick_load);
        action_set_enabled ("game.snapshots",  !loading && !error);
        action_set_enabled ("game.screenshot", !loading && !error);
        action_set_enabled ("game.properties", !loading && !error);
        action_set_enabled ("game.toggle-fullscreen", !loading && !error);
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
                "top-bar-height", view, "top-inset", SYNC_CREATE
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
        if (loading && stack.visible_child_name == "game")
            return;

        yield save_and_close ();

        activate_action ("navigation.pop", null);
    }

    public async void quick_save () {
        try {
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

        var popup = new NotificationPopup (
            "document-save-symbolic",
            _("Snapshot Saved"),
            null
        );
        notification_area.add (popup);
    }

    public async void save_and_close () {
        if (runner == null) {
            update_secondary_window ();
            return;
        }

        try {
            stop_autosave ();
            yield runner.pause ();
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
        try {
            stop_autosave ();
            yield snapshot_manager.save_snapshot (
                runner, this, RESTART
            );
            yield snapshot_manager.trim (UNDO);
        } catch (Error e) {
            DBusError.strip_remote_error (e);
            critical ("Failed to save state and restart: %s", e.message);
        }

        var platform = game.get_effective_platform ();
        var core = CoreRegister.get_instance ().get_core_for_platform (platform);

        was_restarting = true;

        if (platform.platform != runner.platform.platform || core != runner.core) {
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

        var popup = new NotificationPopup (
            "system-reboot-symbolic",
            _("Game Restarted"),
            _("Click to undo")
        );
        popup.clicked.connect (() => {

//            open_screenshot.begin (screenshot);
        });
        notification_area.add (popup);
    }

    private async void auto_save () {
        try {
            yield snapshot_manager.save_snapshot (runner, this, AUTOSAVE);
            yield snapshot_manager.trim (AUTOSAVES);
        } catch (Error e) {
            DBusError.strip_remote_error (e);
            critical ("Failed to save the game: %s", e.message);

            add_toast (new Adw.Toast.format (
                _("Failed to save the game: %s"), e.message)
            );
        }
    }

    private async void load (Snapshot snapshot, SnapshotList? snapshot_list) {
        bool saved_undo = false;

        if (snapshot_list == null || !snapshot_list.has_just_saved ()) {
            try {
                yield snapshot_manager.save_snapshot (runner, this, LOAD);
                saved_undo = true;
            } catch (Error e) {
                DBusError.strip_remote_error (e);
                critical ("Failed to save before loading: %s", e.message);

                add_toast (new Adw.Toast.format (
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
            var snapshot_core = CoreRegister.get_instance ().get_core (snapshot.core_name);
            var snapshot_platform = snapshot.platform;

            assert (snapshot_core != null);

            if (snapshot_platform.platform != runner.platform.platform || snapshot_core != runner.core) {
                yield switch_core (snapshot_core, snapshot.platform, snapshot);
            }

            yield runner.load_snapshot (snapshot, true);
        } catch (Error e) {
            yield show_error_page (e);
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

        var popup = new NotificationPopup (
            "backup-restore-symbolic",
            _("Snapshot Loaded"),
            _("Click to undo")
        );
        popup.clicked.connect (() => {

//            open_screenshot.begin (screenshot);
        });
        notification_area.add (popup);
    }

    static construct {
        install_action ("game.back", null, widget => {
            var self = widget as DisplayPage;

            self.save_and_pop.begin ();
        });

        install_action ("game.exit", null, widget => {
            var self = widget as DisplayPage;

            if (self.standalone) {
                var root = self.get_root ();
                if (root == null)
                    return;

                assert (root is Gtk.Window);

                var window = root as Gtk.Window;
                window.close ();
                return;
            }

            self.save_and_pop.begin ();
        });

        install_action ("game.restart", null, widget => {
            var self = widget as DisplayPage;

            self.close_menu ();
            self.save_and_restart.begin ();
        });

        install_action ("game.quick-save", null, widget => {
            var self = widget as DisplayPage;

            self.close_menu ();
            self.quick_save.begin ();
        });

        install_action ("game.quick-load", null, widget => {
            var self = widget as DisplayPage;

            var snapshot = self.snapshot_manager.quick_load_snapshot;
            if (snapshot != null) {
                self.load.begin (snapshot, null, () => self.close_menu ());
            }
        });

        install_action ("game.snapshots", null, widget => {
            var self = widget as DisplayPage;

            self.show_snapshots ();
        });

        install_action ("game.show-controls", null, widget => {
            var self = widget as DisplayPage;

            self.show_controls (false);
        });

        install_action ("game.screenshot", null, widget => {
            var self = widget as DisplayPage;

            self.do_take_screenshot.begin ();
        });

        install_action ("game.properties", null, widget => {
            var self = widget as DisplayPage;

            new PropertiesDialog (self.game).present (self);
        });

        install_action ("game.toggle-fullscreen", null, widget => {
            var self = widget as DisplayPage;

            self.fullscreen = !self.fullscreen;
        });

        install_action ("game.install-firmware", null, widget => {
            var self = widget as DisplayPage;

            self.install_firmware_and_start ();
        });

        install_action ("game.start-after-poweroff", null, widget => {
            var self = widget as DisplayPage;

            self.set_page ("game");
            self.start_game.begin ();
        });

        install_action ("game.install-extension", "s", (widget, action_name, param) => {
            var self = widget as DisplayPage;

            self.show_extension.begin (param.get_string ());
        });
    }

    private async void show_extension (string extension) {
        // FIXME: Looks like gnome-software can't open add-ons, so
        // link to the app's own page instead
        // var uri = "appstream:%s.Core.%s".printf (
        //     Config.APPLICATION_ID, extension
        // );
        var uri = "appstream:%s".printf (Config.APPLICATION_ID);
        var launcher = new Gtk.UriLauncher (uri);

        var root = get_root ();
        if (root == null)
            return;

        assert (root is Gtk.Window);

        try {
            yield launcher.launch (root as Gtk.Window, null);
        } catch (Error e) {
            if (e.matches (Gtk.DialogError.quark (), Gtk.DialogError.CANCELLED) ||
                e.matches (Gtk.DialogError.quark (), Gtk.DialogError.DISMISSED)) {
                return;
            }

            critical ("Failed to launch URI %s: %s", uri, e.message);

            add_toast (new Adw.Toast.format (
                _("Failed to launch URI: %s"), uri, e.message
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

            secondary_window.close_request.connect (() => {
                if (runner != null)
                    runner.secondary_view_closed ();
                secondary_window = null;

                return Gdk.EVENT_PROPAGATE;
            });
        } else {
            if (secondary_window == null)
                return;

            secondary_window.close ();
            secondary_window = null;
        }
    }

    private async void show_error_page (Error e) {
        var remote = DBusError.get_remote_error (e);

        if (remote == "org.gnome.gitlab.alicem.libhighscore.Error.MissingFirmware") {
            Firmware[] firmware = {};

            try {
                firmware = yield runner.get_used_firmware ();
            } catch (Error error) {
                critical ("Failed to get used firmware: %s", error.message);
                firmware = {};
            }

            string description;

            if (firmware.length == 0) {
                warning ("The core has emitted a missing firmware error, but haven't actually checked it");
                description = _("Install firmware to run the game");
            } else if (firmware.length == 1) {
                description = _("Install %s to run the game").printf (firmware[0].name);
            } else {
                string[] names = {};

                foreach (var f in firmware)
                    names += f.name;

                var joined = string.joinv (", ", names);
                description = _("Install the following firmware to run the game: %s").printf (joined);
            }

            missing_firmware = firmware;

            error_page.show_error (
                _("Missing Firmware"),
                description,
                "preferences-firmware-symbolic",
                _("Install _Firmware"),
                "game.install-firmware"
            );
        } else {
            DBusError.strip_remote_error (e);
            error_page.show_error (
                _("Unable to run the game"),
                _("Failed to start the game: %s").printf (e.message)
            );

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

    public async void start_game () {
        var game_settings = new GameSettings (game);
        bool load_state = game_settings.load_state_on_startup;

        yield start_game_full (load_state);
    }

    public async void start_game_full (bool load_state) {
        try {
            Library.get_instance ().update_last_played (game);
        } catch (Error e) {
            critical ("Failed to update last played: %s", e.message);
        }

        if (snapshot_manager == null) {
            snapshot_manager = new SnapshotManager (game);
            snapshot_manager.notify["quick-load-snapshot"].connect (update_actions);
            yield snapshot_manager.scan ();
        }

        Hs.CoreDescriptor? core = null;
        var snapshot = snapshot_manager.get_latest (true);
        Platform platform = game.platform;

        if (snapshot != null && snapshot.has_state () && snapshot.is_compatible ()) {
            platform = snapshot.platform;

            if (load_state)
                core = CoreRegister.get_instance ().get_core (snapshot.core_name);
        } else {
            load_state = false;
        }

        if (core == null) {
            platform = game.get_effective_platform ();
            core = CoreRegister.get_instance ().get_core_for_platform (platform);
        }

        if (load_state)
            view.show_snapshot (snapshot);

        yield start_runner (core, platform, snapshot, load_state, true);

        try {
            yield snapshot_manager.trim (BOOT_ONLY);
        } catch (Error e) {
            warning ("Failed to trim snapshots: %s", e.message);
        }
    }

    private async void switch_core (Hs.CoreDescriptor? core, Platform platform, Snapshot? initial_snapshot) {
        try {
            yield runner.stop ();
        } catch (Error e) {
            error_page.show_error (_("Unable to stop core"), e.message);
            set_page ("error");
            return;
        }

        runner = null;
        view.runner = null;

        if (initial_snapshot == null)
            view.clear ();

        var snapshot = initial_snapshot ?? snapshot_manager.get_latest (true);

        yield start_runner (core, platform, snapshot, initial_snapshot != null, false);
    }

    private async void start_runner (
        Hs.CoreDescriptor? core,
        Platform platform,
        Snapshot? snapshot,
        bool load_state,
        bool first_time
    ) {
        if (core == null) {
            if (FlatpakUtils.is_flatpak ()) {
                var suggested_core = CoreRegister.get_instance ().get_suggested_core (
                    platform
                );

                if (suggested_core != null && suggested_core.extension != null) {
                    error_page.show_error (
                        _("Missing Core"),
                        _("Install %s extension to run the game").printf (suggested_core.name),
                        "application-x-addon-symbolic",
                        _("Install _Extension"),
                        "game.install-extension",
                        suggested_core.extension
                    );

                    set_page ("error");
                    return;
                }
            }

            error_page.show_error (
                _("Missing Core"),
                _("No %s core found").printf (platform.name),
                "application-x-addon-symbolic"
            );
            set_page ("error");
            return;
        }

        var runner = new Runner (core, platform, game, snapshot, load_state);
        runner.stopped.connect (error => {
            uninhibit (LOGOUT);

            stop_autosave ();

            view.runner = null;
            this.runner = null;

            last_controller_type = null;
            snapshot_manager = null;

            if (error == null)
                return;

            error_page.show_error (_("Game Crashed"), error);
            set_page ("error");
        });

        runner.power_off.connect (() => {
            power_off.begin ();
        });

        runner.home_pressed.connect (() => {
            overlay_menu.setup_menu ();
            show_overlay_menu ();
        });

        runner.show_toast.connect (toast => {
            add_toast (toast);
        });

        this.runner = runner;
        view.runner = runner;

        if (first_time) {
            view.clear_snapshot (false);
            view.grab_focus ();
        }

        runner.screen_set.secondary_layout_changed.connect (() => {
            update_secondary_window ();

            if (secondary_window != null)
                secondary_window.present ();
        });

        update_secondary_window ();

        if (secondary_window != null)
            secondary_window.present ();

        try {
            yield runner.start ();
        } catch (Error e) {
            yield show_error_page (e);
            return;
        }

        show_controller_notification ();

        runner.controller_type_changed.connect (() => {
            if (show_controller_notification_id > 0)
                Source.remove (show_controller_notification_id);

            show_controller_notification_id = Idle.add (() => {
                show_controller_notification ();
                show_controller_notification_id = 0;
                return Source.REMOVE;
            });
        });

        if (first_time && load_state) {
            try {
                if (!yield runner.load_snapshot (snapshot, false))
                    yield runner.reset (true);
            } catch (Error e) {
                DBusError.strip_remote_error (e);
                critical ("Failed to load snapshot: %s", e.message);

                add_toast (new Adw.Toast.format (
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
            if (settings.get_boolean ("pause-when-inactive") && !get_is_active ())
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

        loading = false;

        inhibit (LOGOUT);

        update_autosave ();
        update_actions ();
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

            add_toast (new Adw.Toast.format (
                _("Failed to save data and stop: %s"), e.message)
            );
        }

        error_page.show_error (
            _("Game Powered Off"),
            _("Press Restart to continue"),
            "system-shutdown-symbolic",
            _("Restart"),
            "game.start-after-poweroff",
            null
        );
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

        if (snapshots_open || menu_revealer.reveal_child)
            return false;

        if (!settings.get_boolean ("pause-when-inactive"))
            return true;

        var root = get_root () as Adw.ApplicationWindow;

        if (root.is_active && root.visible_dialog == null)
            return true;

        if (secondary_window != null &&
            secondary_window.is_active &&
            secondary_window.visible_dialog == null) {
            return true;
        }

        return false;
    }

    private string make_subtitle () {
        string view_name = runner?.view_name;
        bool paused = runner == null || runner.paused;

        if (paused && !snapshots_open && !menu_revealer.reveal_child) {
            if (view_name != null && view_name != "")
                return _("%s – Paused").printf (view_name);

            return _("Paused");
        }

        return view_name;
    }

    private void update_paused () {
        if (runner == null || runner.paused)
            uninhibit (IDLE | SUSPEND);
        else
            inhibit (IDLE | SUSPEND);

        update_subtitle ();
        update_autosave ();
    }

    private void update_subtitle () {
        subtitle = make_subtitle ();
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
        var snapshot_list = new SnapshotList (snapshot_manager, this, runner);

        bind_property ("compact", snapshot_list, "compact", SYNC_CREATE);

        snapshot_list.preview.connect (snapshot => {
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
        });
        snapshot_list.load.connect (snapshot => {
            load.begin (snapshot, snapshot_list);
            snapshot_manager.quick_load_snapshot = snapshot;
        });

        snapshot_list.close.connect (() => snapshots_open = false);

        snapshot_list.unmap.connect (() => {
            if (unload_snapshots_idle_id > 0)
                Source.remove (unload_snapshots_idle_id);

            unload_snapshots_idle_id = Idle.add (() => {
                unload_snapshots_idle_id = 0;

                snapshot_list.deinit ();
                snapshots_bin.child = null;
                return Source.REMOVE;
            });
        });

        snapshots_bin.child = snapshot_list;
        snapshots_open = true;

        snapshot_list.grab_focus ();
    }

    private void show_controls (bool startup) {
        overlay_menu.setup_controls (startup);
        show_overlay_menu ();
    }

    private void show_overlay_menu () {
        menu_revealer.reveal_child = true;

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
            save_timeout_cb_id = Timeout.add (AUTOSAVE_DELAY_MS, () => {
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
            });
        } else {
            stop_autosave ();
        }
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
        var manager = InputDeviceManager.get_instance ();

        if (manager.touch_enabled) {
            for (uint i = 0; i < runner.get_n_players (); i++) {
                if (manager.get_device_type (i) == TOUCHSCREEN)
                    return;
            }
        }

        var controller_set = runner.platform.create_controller_set ();
        var controller_type = runner.get_controller_type (0);
        var controller = controller_set.get_controller (controller_type);

        if (last_controller_type != null) {
            var last_controller = controller_set.get_controller (last_controller_type);

            if (last_controller != null) {
                if (controller == last_controller)
                    return;
            }
        }

        var base_platform = runner.platform.platform;
        while (true) {
            var p = base_platform.get_base_platform ();
            if (p == base_platform)
                break;

            base_platform = p;
        }

        var platform = PlatformRegister.get_instance ().get_platform (base_platform);

        var title = _("%s").printf (controller.name);
        var popup = new NotificationPopup (
            controller.icon_name ?? platform.icon_name,
            title,
            _("Click to view controls")
        );
        popup.clicked.connect (() => {
            show_controls (true);
        });
        notification_area.add (popup);

        last_controller_type = controller_type;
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

            add_toast (new Adw.Toast.format (
                _("Failed to open screenshot: %s"), e.message)
            );
        }
    }

    public Gdk.Texture? get_raw_texture () {
        return view.get_raw_texture ();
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

            popup.clicked.connect (() => {
                open_screenshot.begin (file);
            });
            popup.loading = false;
            popup.activatable = true;
            popup.title = _("Screenshot Saved");
            popup.description = _("Click to open");
        } catch (Error e) {
            add_toast (new Adw.Toast.format (
                _("Failed to save screenshot: %s"),
                e.message
            ));
        }
    }

    private void install_firmware_and_start () {
        var dialog = new PreferencesDialog ();
        dialog.show_page ("firmware");
        dialog.present (this);
        dialog.closed.connect (() => {
            try {
                foreach (var f in missing_firmware)
                    f.check ();
            } catch (Error e) {
                // Firmware is still missing
                return;
            }

            set_page ("game");

            if (was_restarting)
                start_game_full.begin (true);
            else
                start_game.begin ();

            was_restarting = false;
            missing_firmware = null;
        });
    }
}
