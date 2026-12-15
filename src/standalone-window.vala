// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/standalone-window.ui")]
public class Highscore.StandaloneWindow : Adw.ApplicationWindow, RunnerWindow {
    [GtkChild]
    private unowned Adw.ToastOverlay toast_overlay;
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Gtk.Stack loading_stack;
    [GtkChild]
    private unowned Revealer loading_revealer;
    [GtkChild]
    private unowned Adw.ToolbarView error_view;

    private DisplayPage? display_page;

    public Runner? runner {
        get {
            return display_page?.runner;
        }
    }

    public StandaloneWindow (Gtk.Application app) {
        Object (application: app);
    }

    construct {
        var settings = new Settings ("app.drey.Highscore.state");

        settings.bind ("standalone-window-maximized", this, "maximized",      GET | SET | GET_NO_CHANGES);
        settings.bind ("standalone-window-width",     this, "default-width",  GET | SET | GET_NO_CHANGES);
        settings.bind ("standalone-window-height",    this, "default-height", GET | SET | GET_NO_CHANGES);

        fullscreened = settings.get_boolean ("standalone-window-fullscreen");

        action_set_enabled ("game.add-to-library", false);

        var detector = TouchDetector.get_instance ();
        if (unlikely (detector != null))
            detector.register (this);

        var group = new Gtk.WindowGroup ();
        group.add_window (this);
    }

    static construct {
        install_action (
            "game.add-to-library", null,
            (Gtk.WidgetActionActivateFunc) add_to_library_cb
        );

        add_binding_action (Gdk.Key.W, CONTROL_MASK, "window.close", null);

        typeof (FadeInSpinner).ensure ();
    }

    private void add_to_library_cb () {
        add_to_library.begin ();
    }

    public void show_error (ErrorPage page) {
        error_view.content = page;
        stack.visible_child_name = "error";
        fullscreened = false;
    }

    public void reset () {
        stack.visible_child_name = "game";
    }

    public async void run_game (Game game) requires (display_page == null) {
        if (LibraryUtils.has_library_dir ()) {
            var library = Library.get_instance ();
            action_set_enabled ("game.add-to-library", !library.has_game (game));
        }

        display_page = new DisplayPage (game, true);

        display_page.bind_property ("window-title", this, "title", SYNC_CREATE);

        display_page.notify["initial-loading"].connect (notify_initial_loading_cb);
        display_page.error.connect (error_cb);

        yield display_page.prepare_game ();
        display_page.start_game.begin ();

        loading_stack.add_child (display_page);

        if (get_realized ())
            Idle.add_once (present_display_page);
        else
            present_display_page ();
    }

    private void notify_initial_loading_cb () {
        if (!display_page.initial_loading)
            loading_revealer.reveal_child = false;
    }

    private void error_cb () {
        loading_revealer.reveal_child = false;
    }

    private void present_display_page () {
        loading_stack.visible_child = display_page;
        display_page.showing ();
        display_page.shown ();
    }

    protected override bool close_request () {
        if (display_page != null) {
            display_page.save_and_close.begin (save_and_close_cb);

            return Gdk.EVENT_STOP;
        }

        return Gdk.EVENT_PROPAGATE;
    }

    private void save_and_close_cb () {
        display_page.hiding ();
        display_page.hidden ();
        display_page = null;
        close ();
    }

    private async void add_to_library () {
        var library = Library.get_instance ();

        try {
            yield library.import_game (runner.game);
        } catch (Error e) {
            toast_overlay.add_toast (
                new Adw.Toast.format (_("Failed to add game: %s"), e.message)
            );
            return;
        }

        action_set_enabled ("game.add-to-library", !library.has_game (runner.game));

        toast_overlay.add_toast (new Adw.Toast (_("Game Added")));
    }

    [GtkCallback]
    private void spinner_revealed_cb () {
        if (!loading_revealer.child_revealed)
            loading_revealer.visible = false;
    }
}
