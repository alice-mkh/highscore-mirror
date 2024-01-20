// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/standalone-window.ui")]
public class Highscore.StandaloneWindow : Adw.ApplicationWindow, RunnerWindow {
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Adw.StatusPage error_page;

    private DisplayView? display_view;

    public Game? running_game {
        get {
            if (display_view != null)
                return display_view.game;

            return null;
        }
    }

    public StandaloneWindow (Gtk.Application app) {
        Object (application: app);
    }

    construct {
        var settings = new Settings ("org.gnome.World.Highscore2");

        settings.bind ("window-maximized", this, "maximized", DEFAULT);
        settings.bind ("window-width", this, "default-width", DEFAULT);
        settings.bind ("window-height", this, "default-height", DEFAULT);
    }

    public void show_error (string message) {
        error_page.title = _("Unable to run the game");
        error_page.description = message;
        stack.visible_child_name = "error";
    }

    public void run_game (Game game) {
        display_view = new DisplayView (game) {
            primary = true
        };

        bind_property ("is-active", display_view, "is-toplevel-active", SYNC_CREATE);
        display_view.bind_property ("window-title", this, "title", SYNC_CREATE);

        stack.add_child (display_view);
        stack.visible_child = display_view;

        display_view.start_game.begin ();
    }

    protected override bool close_request () {
        if (display_view != null) {
            display_view.save_and_close.begin (() => {
                display_view = null;
                close ();
            });
            return Gdk.EVENT_STOP;
        }

        return Gdk.EVENT_PROPAGATE;
    }
}
