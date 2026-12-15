// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/main-window.ui")]
public class Highscore.MainWindow : Adw.ApplicationWindow, RunnerWindow {
    [GtkChild]
    private unowned Adw.ToastOverlay toast_overlay;
    [GtkChild]
    private unowned ScalingNavView nav_view;
    [GtkChild]
    private unowned LibraryPage library_page;

    private DisplayPage? display_page;

    public Runner? runner {
        get {
            if (display_page != null)
                return display_page.runner;

            return null;
        }
    }

    public MainWindow (Gtk.Application app) {
        Object (application: app);
    }

    construct {
        var settings = new Settings ("app.drey.Highscore.state");

        settings.bind ("main-window-maximized", this, "maximized",      GET | SET | GET_NO_CHANGES);
        settings.bind ("main-window-width",     this, "default-width",  GET | SET | GET_NO_CHANGES);
        settings.bind ("main-window-height",    this, "default-height", GET | SET | GET_NO_CHANGES);

        var detector = TouchDetector.get_instance ();
        if (detector != null)
            detector.register (this);

        var group = new Gtk.WindowGroup ();
        group.add_window (this);
    }

    static construct {
        typeof (ScalingNavView).ensure ();

        add_binding_action (Gdk.Key.W, CONTROL_MASK, "window.close", null);
    }

    protected override bool close_request () {
        if (display_page != null) {
            display_page.save_and_close.begin (save_and_close_cb);

            return Gdk.EVENT_STOP;
        }

        return Gdk.EVENT_PROPAGATE;
    }

    private void save_and_close_cb () {
        display_page = null;
        close ();
    }

    [GtkCallback]
    private async void game_activated_cb (Game game, Gtk.Widget? thumbnail) {
        var app = application as Application;
        if (app.try_focus_existing_window (game))
            return;

        if (display_page != null)
            return;

        display_page = new DisplayPage (game, false);

        display_page.shown.connect (display_page_shown_cb);
        display_page.hiding.connect (display_page_hiding_cb);
        display_page.hidden.connect (display_page_hidden_cb);

        display_page.bind_property ("window-title", this, "title", SYNC_CREATE);

        nav_view.subpage = display_page;
        nav_view.thumbnail = thumbnail;

        yield display_page.prepare_game ();

        nav_view.show_subpage = true;

        yield display_page.start_game ();

        toast_overlay.dismiss_all ();
    }

    private void display_page_shown_cb () {
        add_css_class ("display-window");
    }

    private void display_page_hiding_cb () {
        remove_css_class ("display-window");
    }

    private void display_page_hidden_cb () {
        display_page = null;
        nav_view.subpage = null;
        nav_view.thumbnail = null;
        title = _("Highscore");
    }

    [GtkCallback]
    private Graphene.Rect? nav_view_get_subpage_bounds_cb () {
        if (display_page == null)
            return null;

        return display_page.get_display_bounds ();
    }

    public void show_games () {
        library_page.show_games ();
    }

    public void run_search (string terms) {
        library_page.run_search (terms);
    }

    public async void run_game (Game game, Gtk.Widget? thumbnail) {
        library_page.activate_game (game, thumbnail);
    }
}
