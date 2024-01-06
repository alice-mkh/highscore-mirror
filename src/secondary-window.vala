// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/secondary-window.ui")]
public class Highscore.SecondaryWindow : Adw.ApplicationWindow {
    [GtkChild]
    private unowned GameView view;

    public Window primary_window { get; construct; }
    public string subtitle { get; set; }

    public SecondaryWindow (Window primary_window) {
        Object (
            primary_window: primary_window,
            application: primary_window.application
        );
    }

    static construct {
        install_action ("game.screenshot", null, widget => {
            var self = widget as SecondaryWindow;

            Screenshot.take_screenshot.begin (self.view);
        });
    }

    protected override void map () {
        base.map ();

        var runner = primary_window.runner;

        runner.bind_property ("secondary-view-name", this, "subtitle", SYNC_CREATE);

        runner.stopped.connect (() => {
            close ();
        });

        view.runner = runner;
        title = runner.game.title;

        view.grab_focus ();
    }
}
