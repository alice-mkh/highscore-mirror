// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/window.ui")]
public class Highscore.Window : Adw.ApplicationWindow {
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Adw.StatusPage empty_page;
    [GtkChild]
    private unowned GameView view;
    [GtkChild]
    private unowned Adw.Bin platform_area;
    [GtkChild]
    private unowned Adw.WindowTitle game_title;
    [GtkChild]
    private unowned Adw.StatusPage error_page;

    public Runner runner { get; private set; }

    private SecondaryWindow? secondary_window;

    private Settings settings;

    private Binding title_binding;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    construct {
        empty_page.icon_name = @"$(Config.APPLICATION_ID)-symbolic";

        settings = new Settings ("org.gnome.World.Highscore2");

        settings.changed["pause-when-inactive"].connect (() => {
            if (get_is_active () || runner == null || !runner.running)
                return;

            if (settings.get_boolean ("pause-when-inactive"))
                runner.pause.begin ();
            else
                runner.resume.begin ();
        });

        set_page ("empty");

        var gamepad_manager = GamepadManager.get_instance ();
        gamepad_manager.gamepad_added.connect (connect_gamepad);
    }

    private void set_page (string page) {
        if (page == "game") {
            stack.visible_child_name = "game";
            view.grab_focus ();

            action_set_enabled ("game.close", true);
            action_set_enabled ("game.reset", true);
            action_set_enabled ("game.save-state", true);
            action_set_enabled ("game.load-state", true);
            action_set_enabled ("game.screenshot", true);

            if (title_binding == null) {
                title_binding = game_title.bind_property (
                    "title", this, "title", SYNC_CREATE
                );
            }
        } else if (page == "empty") {
            stack.visible_child_name = "empty";

            action_set_enabled ("game.close", false);
            action_set_enabled ("game.reset", false);
            action_set_enabled ("game.save-state", false);
            action_set_enabled ("game.load-state", false);
            action_set_enabled ("game.screenshot", false);

            if (title_binding != null) {
                title_binding.unbind ();
                title_binding = null;
            }

            title = _("Highscore");
        } else if (page == "error") {
            stack.visible_child_name = "error";

            action_set_enabled ("game.close", false);
            action_set_enabled ("game.reset", false);
            action_set_enabled ("game.save-state", false);
            action_set_enabled ("game.load-state", false);
            action_set_enabled ("game.screenshot", false);

            if (title_binding != null) {
                title_binding.unbind ();
                title_binding = null;
            }

            title = _("Highscore");
        }
    }

    private async void save_and_close () {
        try {
            yield runner.save_state ();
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
            yield runner.save_state ();
            yield runner.reset ();
        } catch (Error e) {
            critical ("Failed to save state and reset: %s", e.message);
        }

        view.grab_focus ();
    }

    private async void save () {
        try {
            yield runner.save_state ();
        } catch (Error e) {
            critical ("Failed to save state: %s", e.message);
        }

        view.grab_focus ();
    }

    private async void load () {
        try {
            yield runner.load_state ();
            view.grab_focus ();
        } catch (Error e) {
            error_page.title = _("Failed to load save state");
            error_page.description = e.message;
            set_page ("error");
            view.runner = null;
            runner = null;
        }
    }

    static construct {
        install_action ("game.open", null, widget => {
            var self = widget as Window;

            self.open_game.begin ();
        });

        install_action ("game.close", null, widget => {
            var self = widget as Window;

            self.save_and_close.begin (() => {
                self.set_page ("empty");
            });
        });

        install_action ("game.reset", null, widget => {
            var self = widget as Window;

            self.save_and_reset.begin ();
        });

        install_action ("game.save-state", null, widget => {
            var self = widget as Window;

            self.save.begin ();
        });

        install_action ("game.load-state", null, widget => {
            var self = widget as Window;

            self.load.begin ();
        });

        install_action ("game.screenshot", null, widget => {
            var self = widget as Window;

            Screenshot.take_screenshot.begin (self.view);
        });
    }

    protected override bool close_request () {
        if (runner == null)
            return Gdk.EVENT_PROPAGATE;

        save_and_close.begin (close);

        return Gdk.EVENT_STOP;
    }

    [GtkCallback]
    private void notify_active_cb () {
        if (!settings.get_boolean ("pause-when-inactive"))
            return;

        if (runner == null || !runner.running)
            return;

        if (get_is_active ())
            runner.resume.begin ();
        else
            runner.pause.begin ();
    }

    private async void open_game () {
        var dialog = new Gtk.FileDialog ();
        File? file = null;

        var filters = new ListStore (typeof (Gtk.FileFilter));
        var filter = new Gtk.FileFilter ();

        var mime_types = PlatformRegister.get_register ().list_mime_types ();
        foreach (var mime_type in mime_types)
            filter.add_mime_type (mime_type);

        filter.name = _("Games");
        filters.append (filter);
        dialog.filters = filters;

        dialog.title = _("Open Game");

        try {
            file = yield dialog.open (this, null);
        } catch (Gtk.DialogError e) {
            return;
        } catch (Error e) {
            error_page.title = _("Unable to run the game");
            error_page.description = _("Failed to open file: %s").printf (e.message);
            set_page ("error");
            return;
        }

        if (file == null)
            return;

        yield run_game (file);
    }

    private void update_secondary_window () {
        if (runner != null && runner.get_secondary_screen_layout () != null) {
            if (secondary_window != null)
                return;

            secondary_window = new SecondaryWindow (this);
            secondary_window.notify["is-active"].connect (notify_active_cb);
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

    public async void run_game (File file) {
        if (runner != null) {
            try {
                yield runner.save_state ();
                yield runner.stop ();
                view.runner = null;
                runner = null;
            } catch (Error e) {
                critical ("Failed to save and close the game: %s", e.message);
            }
        }

        string mime_type = null;

        try {
            var info = yield file.query_info_async (
                FileAttribute.STANDARD_CONTENT_TYPE,
                NONE
            );

            var content_type = info.get_content_type ();
            mime_type = ContentType.get_mime_type (content_type);
        } catch (Error e) {
            error_page.title = _("Unable to run the game");
            error_page.description = _("Failed to query MIME type: %s").printf (e.message);
            set_page ("error");
            return;
        }

        var platforms = PlatformRegister.get_register ().list_platforms_for_mime_type (mime_type);
        Game game = null;

        foreach (var platform in platforms) {
            try {
                var parser = GameParser.create (platform, file);

                if (parser.parse ()) {
                    game = parser.create_game ();
                    break;
                }
            } catch (Error e) {
                error_page.title = _("Unable to run the game");
                error_page.description = _("Failed to parse the game: %s").printf (e.message);
                set_page ("error");
                return;
            }
        }

        if (game == null) {
            error_page.title = _("Unable to run the game");
            error_page.description = _("No matching platform found");
            set_page ("error");
            return;
        }

        var cores = CoreRegister.get_register ().find_registrars_for_platform (
            game.platform.platform
        );

        if (cores.length == 0) {
            error_page.title = _("Unable to run the game");
            error_page.description = _("No matching core found");
            set_page ("error");
            return;
        }

        view.clear ();

        runner = new Runner (cores[0].filename, game);
        runner.stopped.connect (error => {
            view.runner = null;
            runner = null;

            if (error == null)
                return;

            error_page.title = _("Game Crashed");
            error_page.description = error;
            set_page ("error");
        });

        view.runner = runner;

        runner.secondary_screen_layout_changed.connect (() => {
            update_secondary_window ();

            if (secondary_window != null) {
                secondary_window.show_game ();
                secondary_window.present ();
            }
        });

        update_secondary_window ();

        var gamepad_manager = GamepadManager.get_instance ();
        foreach (var gamepad in gamepad_manager.get_gamepads ())
            connect_gamepad (gamepad);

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
            runner = null;
            update_secondary_window ();
            return;
        }

        try {
            if (!yield runner.load_state ())
                yield runner.reset ();
        } catch (Error e) {
            error_page.title = _("Failed to load state");
            error_page.description = e.message;
            set_page ("error");
            try {
                yield runner.stop ();
            } catch (Error e2) {
                critical ("Failed to stop core: %s", e2.message);
            }
            view.runner = null;
            runner = null;
            update_secondary_window ();
            return;
        }

        try {
            if (settings.get_boolean ("pause-when-inactive") && !get_is_active ())
                yield runner.pause ();
        } catch (Error e) {
            critical ("Failed to pause the game: %s", e.message);
        }

        platform_area.child = runner.create_header_widget ();
        platform_area.visible = platform_area.child != null;

        game_title.title = game.title;

        runner.bind_property ("view-name", game_title, "subtitle", SYNC_CREATE);

        set_page ("game");

        if (secondary_window != null) {
            secondary_window.show_game ();
            secondary_window.present ();
        }
    }

    private void connect_gamepad (Gamepad gamepad) {
        if (runner == null)
            return;

        gamepad.button_pressed.connect (runner.gamepad_button_pressed);
        gamepad.button_released.connect (runner.gamepad_button_released);
        gamepad.analog_moved.connect (runner.gamepad_analog_moved);
    }

    private bool get_is_active () {
        if (is_active)
            return true;

        if (secondary_window != null && secondary_window.is_active)
            return true;

        return false;
    }
}

