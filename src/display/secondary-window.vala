// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/display/secondary-window.ui")]
public class Highscore.SecondaryWindow : Adw.ApplicationWindow {
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned FullscreenView fullscreen_view;
    [GtkChild]
    private unowned GameView view;
    [GtkChild]
    private unowned Adw.StatusPage error_page;
    [GtkChild]
    private unowned Gtk.MenuButton menu_button;

    public unowned Runner runner { get; construct; }
    public string view_title { get; set; }
    public string subtitle { get; set; }

    private Binding top_inset_binding;

    private Settings settings;

    public SecondaryWindow (Runner runner) {
        Object (runner: runner);
    }

    construct {
        settings = new Settings ("org.gnome.World.Highscore2.state");

        settings.bind ("secondary-window-maximized",  this, "maximized",      GET | SET | GET_NO_CHANGES);
        settings.bind ("secondary-window-fullscreen", this, "fullscreened",   GET | SET | GET_NO_CHANGES);
        settings.bind ("secondary-window-width",      this, "default-width",  GET | SET | GET_NO_CHANGES);
        settings.bind ("secondary-window-height",     this, "default-height", GET | SET | GET_NO_CHANGES);

        if (fullscreened) {
            string monitor_connector = settings.get_string ("secondary-window-monitor");

            if (monitor_connector != "") {
                var monitors = get_display ().get_monitors ();

                for (uint i = 0; i < monitors.get_n_items (); i++) {
                    var monitor = monitors.get_item (i) as Gdk.Monitor;

                    if (monitor.valid && monitor.connector == monitor_connector) {
                        fullscreen_on_monitor (monitor);
                        break;
                    }
                }
            }
        }

        view.runner = runner;

        if (runner != null)
            runner.stopped.connect (game_stopped);

        runner.game.bind_property ("title", this, "view-title", SYNC_CREATE);

        runner.notify["secondary-view-name"].connect (update_title);
        runner.notify["paused"].connect (update_title);

        update_title ();

        notify["fullscreened"].connect (update_fullscreen);

        update_fullscreen ();

        fullscreen_view.track_menu_button (menu_button);
    }

    private string make_subtitle () {
        string view_name = runner.secondary_view_name;
        bool paused = runner.paused;

        if (paused) {
            if (view_name != null && view_name != "")
                return _("%s – Paused").printf (view_name);

            return _("Paused");
        }

        return view_name;
    }

    private void update_title () {
        subtitle = make_subtitle ();

        if (subtitle == null || subtitle == "")
            title = view_title;
        else
            title = _("%s (%s)").printf (view_title, subtitle);
    }

    static construct {
        install_action ("game.screenshot", null, widget => {
            var self = widget as SecondaryWindow;

            Screenshot.take_screenshot.begin (self.view);
        });

        install_action ("game.toggle-fullscreen", null, widget => {
            var self = widget as SecondaryWindow;

            self.fullscreened = !self.fullscreened;
        });
    }

    protected override bool close_request () {
        if (fullscreened)
            remember_monitor ();

        view.runner = null;

        return base.close_request ();
    }

    protected override void map () {
        base.map ();

        view.grab_focus ();
    }

    private void game_stopped (string? error) {
        if (error != null) {
            error_page.title = _("Game Crashed");
            error_page.description = error;
            stack.visible_child_name = "error";

            fullscreened = false;

            action_set_enabled ("game.screenshot", false);
            action_set_enabled ("game.toggle-fullscreen", false);
        }

        runner.stopped.disconnect (game_stopped);

        view.runner = null;
    }

    private void remember_monitor () {
        var monitor = get_display ().get_monitor_at_surface (get_surface ());

        if (monitor != null)
            settings.set_string ("secondary-window-monitor", monitor.connector);
        else
            settings.reset ("secondary-window-monitor");
    }

    private void update_fullscreen () {
        if (fullscreened) {
            if (get_mapped ())
                remember_monitor ();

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
}
