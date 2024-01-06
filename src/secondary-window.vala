// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/secondary-window.ui")]
public class Highscore.SecondaryWindow : Adw.ApplicationWindow {
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned GameView view;
    [GtkChild]
    private unowned Adw.WindowTitle game_title;
    [GtkChild]
    private unowned Adw.StatusPage error_page;

    public Window primary_window { get; construct; }
    public string subtitle { get; set; }

    private Binding? title_binding;
    private Binding? subtitle_binding;

    private Runner? runner;

    public SecondaryWindow (Window primary_window) {
        Object (
            primary_window: primary_window,
            application: primary_window.application
        );
    }

    construct {
        setup_runner ();

        primary_window.notify["runner"].connect (() => {
            if (primary_window.runner == null)
                return;

            setup_runner ();
        });
    }

    static construct {
        install_action ("game.screenshot", null, widget => {
            var self = widget as SecondaryWindow;

            Screenshot.take_screenshot.begin (self.view);
        });
    }

    private void set_page (string page) {
        if (page == "game") {
            stack.visible_child_name = "game";
            view.grab_focus ();

            action_set_enabled ("game.screenshot", true);

            if (title_binding == null) {
                title_binding = game_title.bind_property (
                    "title", this, "title", SYNC_CREATE
                );
            }
        } else if (page == "error") {
            stack.visible_child_name = "error";

            action_set_enabled ("game.screenshot", false);

            if (title_binding != null) {
                title_binding.unbind ();
                title_binding = null;
            }

            title = _("Highscore");
        }
    }

    protected override void map () {
        base.map ();

        view.grab_focus ();
    }

    private void game_stopped (string? error) {
        if (error != null) {
            error_page.title = _("Game Crashed");
            error_page.description = error;
            set_page ("error");
        }

        subtitle_binding.unbind ();
        subtitle_binding = null;

        runner.stopped.disconnect (game_stopped);
        runner = null;

        view.runner = null;
    }

    public void show_game () {
        subtitle_binding = runner.bind_property (
            "secondary-view-name", this, "subtitle", SYNC_CREATE
        );

        game_title.title = runner.game.title;

        set_page ("game");
    }

    private void setup_runner () {
        view.clear ();

        runner = primary_window.runner;

        view.runner = runner;

        if (runner != null)
            runner.stopped.connect (game_stopped);
    }
}
