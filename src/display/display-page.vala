// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/display/display-page.ui")]
public class Highscore.DisplayPage : Adw.NavigationPage {
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Gtk.Stack header_stack;
    [GtkChild]
    private unowned Gtk.Revealer loading_revealer;
    [GtkChild]
    private unowned FullscreenView fullscreen_view;
    [GtkChild]
    private unowned GameView view;
    [GtkChild]
    private unowned Adw.Bin platform_area;
    [GtkChild]
    private unowned Adw.StatusPage error_page;
    [GtkChild]
    private unowned Gtk.MenuButton primary_menu_button;
    [GtkChild]
    private unowned Gtk.MenuButton secondary_menu_button;
    [GtkChild]
    private unowned Adw.OverlaySplitView split_view;

    public Game game { get; construct; }
    public bool standalone { get; construct; }

    public unowned Runner runner { get; private set; }
    public string window_title { get; private set; }
    public string subtitle { get; set; }
    public bool fullscreen { get; set; }
    public bool compact { get; set; }

    public bool loading { get; set; }

    private SecondaryWindow? secondary_window;

    private Settings settings;
    private Binding fullscreen_binding;
    private Binding top_inset_binding;

    private uint inhibit_cookie;
    private Gtk.ApplicationInhibitFlags inhibit_flags;

    private SnapshotManager snapshot_manager;
    private bool snapshots_open;
    private Adw.Dialog? snapshots_dialog;
    private bool transitioning_snapshots;

    private bool loading_snapshot;

    public DisplayPage (Game game, bool standalone) {
        Object (game: game, standalone: standalone);
    }

    construct {
        settings = new Settings ("org.gnome.World.Highscore2");

        settings.changed["pause-when-inactive"].connect (() => {
            if (runner == null || !runner.running)
                return;

            if (get_is_active ())
                runner.resume.begin ();
            else
                runner.pause.begin ();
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

        var settings = new Settings ("org.gnome.World.Highscore2.state");

        fullscreen = settings.get_boolean (
            standalone ? "standalone-window-fullscreen" : "main-window-fullscreen"
        );

        notify["fullscreen"].connect (update_fullscreen);

        update_fullscreen ();

        loading = true;

        game.bind_property ("title", this, "title", SYNC_CREATE);

        fullscreen_view.track_menu_button (primary_menu_button);
        fullscreen_view.track_menu_button (secondary_menu_button);

        split_view.notify["show-sidebar"].connect (() => {
            if (!split_view.show_sidebar) {
                snapshots_open = false;

                if (!loading_snapshot) {
                    view.clear_snapshot (false);

                    if (secondary_window != null) {
                        secondary_window.snapshots_open = false;
                        secondary_window.clear_snapshot (false);
                    }
                }

                Idle.add_once (() => {
                    view.grab_focus ();
                });
            }

            update_active ();
        });

        notify["compact"].connect (update_compact);
    }

    protected override void map () {
        base.map ();

        var window = get_root () as Gtk.Window;

        window.notify["is-active"].connect (update_active);
        window.notify["visible-dialog"].connect (update_active);

        action_set_enabled ("game.exit", window is MainWindow);
    }

    protected override void unmap () {
        var window = get_root () as Gtk.Window;

        window.notify["is-active"].disconnect (update_active);
        window.notify["visible-dialog"].disconnect (update_active);

        base.unmap ();

        action_set_enabled ("game.exit", false);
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

        action_set_enabled ("game.reset",      !loading && !error);
        action_set_enabled ("game.save-state", !loading && !error);
        action_set_enabled ("game.load-state", !loading && !error);
        action_set_enabled ("game.screenshot", !loading && !error);
        action_set_enabled ("game.properties", !loading && !error);
        action_set_enabled ("game.toggle-fullscreen", !loading && !error);
    }

    private void update_fullscreen () {
        var settings = new Settings ("org.gnome.World.Highscore2.state");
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
        }

        update_actions ();
    }

    private async void save_and_pop () {
        if (loading && stack.visible_child_name == "game")
            return;

        yield save_and_close ();

        activate_action ("navigation.pop", null);
    }

    public async void save_and_close () {
        if (runner == null) {
            update_secondary_window ();
            return;
        }

        try {
            yield runner.pause ();
            yield snapshot_manager.save_snapshot (runner, true);
            yield snapshot_manager.trim_autosaves ();
            yield runner.stop ();
            view.runner = null;
            runner = null;
            update_secondary_window ();
        } catch (Error e) {
            critical ("Failed to save state and close: %s", e.message);
            view.runner = null;
            runner = null;
        }
    }

    private async void save_and_reset () {
        try {
            yield snapshot_manager.save_snapshot (runner, true);
            yield snapshot_manager.trim_autosaves ();
            yield runner.reset ();
        } catch (Error e) {
            critical ("Failed to save state and reset: %s", e.message);
        }

        view.grab_focus ();
    }

    private async void load (Snapshot snapshot, SnapshotList? snapshot_list) {
        if (snapshot_list == null || !snapshot_list.has_just_saved ()) {
            try {
                yield snapshot_manager.save_snapshot (runner, true);
            } catch (Error e) {
                critical ("Failed to save before loading: %s", e.message);
            }
        }

        loading_snapshot = true;

        if (snapshot_list != null)
            snapshot_list.close ();

        view.show_snapshot (snapshot);

        if (secondary_window != null)
            secondary_window.show_snapshot (snapshot);

        try {
            yield runner.load_snapshot (snapshot, true);

            view.clear_snapshot (false);

            if (secondary_window != null)
                secondary_window.clear_snapshot (false);

            view.grab_focus ();
        } catch (Error e) {
            error_page.title = _("Failed to load save state");
            error_page.description = e.message;
            set_page ("error");
            view.runner = null;
            runner = null;
        }

        loading_snapshot = false;
    }

    static construct {
        install_action ("game.exit", null, widget => {
            var self = widget as DisplayPage;

            self.save_and_pop.begin ();
        });

        install_action ("game.reset", null, widget => {
            var self = widget as DisplayPage;

            self.save_and_reset.begin ();
        });

        install_action ("game.savestates", null, widget => {
            var self = widget as DisplayPage;

            self.show_savestates ();
        });

        install_action ("game.screenshot", null, widget => {
            var self = widget as DisplayPage;

            Screenshot.take_screenshot.begin (self.view);
        });

        install_action ("game.properties", null, widget => {
            var self = widget as DisplayPage;

            new PropertiesDialog (self.game).present (self);
        });

        install_action ("game.toggle-fullscreen", null, widget => {
            var self = widget as DisplayPage;

            self.fullscreen = !self.fullscreen;
        });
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

    public async void start_game () {
        bool load_state = settings.get_boolean ("load-state-on-startup");

        if (snapshot_manager == null) {
            snapshot_manager = new SnapshotManager (game);
            yield snapshot_manager.scan ();
        }

        var snapshot = snapshot_manager.get_latest ();
        if (snapshot == null)
            load_state = false;

        if (load_state)
            view.show_snapshot (snapshot);

        var cores = CoreRegister.get_register ().find_registrars_for_platform (
            game.platform.platform
        );

        if (cores.length == 0) {
            error_page.title = _("Unable to run the game");
            error_page.description = _("No matching core found");
            set_page ("error");
            return;
        }

        var runner = new Runner (cores[0].filename, game, snapshot);
        runner.stopped.connect (error => {
            uninhibit (LOGOUT);

            view.runner = null;
            this.runner = null;

            if (error == null)
                return;

            error_page.title = _("Game Crashed");
            error_page.description = error;
            set_page ("error");
        });

        runner.home_pressed.connect (() => {
            save_and_pop.begin ();
        });

        this.runner = runner;
        view.runner = runner;
        view.clear_snapshot (false);
        view.grab_focus ();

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
            error_page.title = _("Unable to run the game");
            error_page.description = _("Failed to start the game: %s").printf (e.message);
            set_page ("error");
            try {
                yield runner.stop ();
            } catch (Error e2) {
                critical ("Failed to stop core: %s", e2.message);
            }
            view.runner = null;
            this.runner = null;
            update_secondary_window ();
            return;
        }

        try {
            if (!load_state || !yield runner.load_snapshot (snapshot, false))
                yield runner.reset ();
        } catch (Error e) {
            if (load_state && snapshot != null)
                error_page.title = _("Failed to load state");
            else
                error_page.title = _("Failed to reset game");

            error_page.description = e.message;
            set_page ("error");
            try {
                yield runner.stop ();
            } catch (Error e2) {
                critical ("Failed to stop core: %s", e2.message);
            }
            view.runner = null;
            this.runner = null;
            update_secondary_window ();
            return;
        }

        try {
            if (settings.get_boolean ("pause-when-inactive") && !get_is_active ())
                yield runner.pause ();
        } catch (Error e) {
            critical ("Failed to pause the game: %s", e.message);
        }

        platform_area.child = runner.create_header_widget (fullscreen_view);
        platform_area.visible = platform_area.child != null;

        runner.notify["paused"].connect (update_paused);
        runner.notify["view-name"].connect (update_subtitle);

        update_paused ();

        loading = false;

        inhibit (LOGOUT);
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

        if (split_view.show_sidebar || snapshots_dialog != null || transitioning_snapshots)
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

    [GtkCallback]
    private void spinner_map_cb (Gtk.Widget widget) {
        var spinner = widget as Gtk.Spinner;
        spinner.spinning = true;
    }

    [GtkCallback]
    private void spinner_unmap_cb (Gtk.Widget widget) {
        var spinner = widget as Gtk.Spinner;
        spinner.spinning = false;
    }

    private string make_subtitle () {
        string view_name = runner.view_name;
        bool paused = runner.paused;

        if (paused && !snapshots_open) {
            if (view_name != null && view_name != "")
                return _("%s – Paused").printf (view_name);

            return _("Paused");
        }

        return view_name;
    }

    private void update_paused () {
        if (runner.paused)
            uninhibit (IDLE | SUSPEND);
        else
            inhibit (IDLE | SUSPEND);

        update_subtitle ();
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

    private SnapshotList create_snapshot_list (bool compact) {
        var snapshot_list = new SnapshotList (snapshot_manager, runner, compact);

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
        });

        return snapshot_list;
    }

    private void show_snapshots_dialog () {
        var snapshot_list = create_snapshot_list (true);

        snapshot_list.close.connect (() => {
            snapshots_dialog.close ();
        });

        snapshots_dialog = new Adw.Dialog () {
            title = _("Snapshots"),
            child = snapshot_list,
            presentation_mode = BOTTOM_SHEET,
        };

        snapshots_dialog.closed.connect (() => {
            snapshots_dialog = null;
            snapshots_open = false;

            if (!loading_snapshot)
                view.clear_snapshot (false);

            update_active ();

            if (!loading_snapshot && secondary_window != null) {
                secondary_window.snapshots_open = false;
                secondary_window.clear_snapshot (false);
            }

            Idle.add_once (() => {
                view.grab_focus ();
            });
        });

        snapshots_dialog.present (this);
        snapshots_open = true;

        update_active ();

        if (secondary_window != null)
            secondary_window.snapshots_open = false;
    }

    private void show_snapshots_sidebar () {
        var snapshot_list = create_snapshot_list (false);

        snapshot_list.close.connect (() => {
            split_view.show_sidebar = false;
        });

        snapshot_list.unmap.connect (() => {
            Idle.add_once (() => {
                snapshot_list.deinit ();
                split_view.sidebar = null;
            });
        });

        split_view.sidebar = snapshot_list;
        split_view.show_sidebar = true;

        snapshot_list.grab_focus ();
    }

    private void show_savestates () {
        snapshots_open = true;

        if (secondary_window != null)
            secondary_window.snapshots_open = true;

        if (compact)
            show_snapshots_dialog ();
        else
            show_snapshots_sidebar ();
    }

    private void update_compact () {
        if (!snapshots_open)
            return;

        transitioning_snapshots = true;

        if (compact) {
            split_view.show_sidebar = false;
            show_snapshots_dialog ();
        } else {
            if (snapshots_dialog != null)
                snapshots_dialog.close ();

            show_snapshots_sidebar ();
        }

        snapshots_open = true;

        if (secondary_window != null)
            secondary_window.snapshots_open = true;

        transitioning_snapshots = false;
    }
}
