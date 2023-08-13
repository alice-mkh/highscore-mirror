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

    private Runner runner;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    construct {
        empty_page.icon_name = @"$(Config.APPLICATION_ID)-symbolic";

        action_set_enabled ("game.reset", false);
        action_set_enabled ("game.save-state", false);
        action_set_enabled ("game.load-state", false);
    }

    static construct {
        install_action ("game.open", null, widget => {
            var self = widget as Window;

            self.open_game.begin ();
        });

        install_action ("game.reset", null, widget => {
            var self = widget as Window;

            self.runner.reset ();

            self.platform_area.child = self.runner.create_header_widget ();
            self.platform_area.visible = self.platform_area.child != null;

            self.view.grab_focus ();
        });

        install_action ("game.save-state", null, widget => {
            var self = widget as Window;

            self.runner.save_data ();
            self.runner.save_state ();
            self.runner.save_screenshot ();
            self.view.grab_focus ();
        });

        install_action ("game.load-state", null, widget => {
            var self = widget as Window;

            self.runner.load_state ();
            self.view.grab_focus ();

            self.platform_area.child = self.runner.create_header_widget ();
            self.platform_area.visible = self.platform_area.child != null;
        });
    }

    private async void open_game () {
        var dialog = new Gtk.FileDialog ();
        File? file = null;

        var filters = new ListStore (typeof (Gtk.FileFilter));
        var filter = new Gtk.FileFilter ();
        filter.add_mime_type ("application/x-fds-disk");
        filter.add_mime_type ("application/x-gameboy-rom");
        filter.add_mime_type ("application/x-gameboy-color-rom");
        filter.add_mime_type ("application/x-gba-rom");
        filter.add_mime_type ("application/x-gamegear-rom");
        filter.add_mime_type ("application/x-sms-rom");
        filter.add_mime_type ("application/x-nes-rom");
        filter.add_mime_type ("application/x-sg1000-rom");
        filter.name = _("Games");
        filters.append (filter);
        dialog.filters = filters;

        try {
            file = yield dialog.open (this, null);
        } catch (Gtk.DialogError e) {
            return;
        } catch (Error e) {
            critical ("Couldn't open file: %s", e.message);
        }

        if (file == null)
            return;

        if (runner != null) {
            runner.save_data ();
            runner.save_state ();
            runner.save_screenshot ();
            runner.stop ();
            runner = null;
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
            critical ("Couldn't query MIME type: %s", e.message);
        }

        Hs.Platform platform;

        if (mime_type == "application/x-fds-disk")
            platform = FAMICOM_DISK_SYSTEM;
        else if (mime_type == "application/x-gameboy-rom")
            platform = GAME_BOY;
        else if (mime_type == "application/x-gba-rom")
            platform = GAME_BOY_ADVANCE;
        else if (mime_type == "application/x-gameboy-color-rom")
            platform = GAME_BOY_COLOR;
        else if (mime_type == "application/x-gamegear-rom")
            platform = GAME_GEAR;
        else if (mime_type == "application/x-sms-rom")
            platform = MASTER_SYSTEM;
        else if (mime_type == "application/x-nes-rom")
            platform = NES;
        else if (mime_type == "application/x-sg1000-rom")
            platform = SG1000;
        else
            platform = Hs.Platform.UNKNOWN;

        string core_name = "";

        switch (platform) {
        case GAME_BOY:
        case GAME_BOY_COLOR:
        case GAME_BOY_ADVANCE:
            core_name = "mgba";
            break;
        case NES:
        case FAMICOM_DISK_SYSTEM:
            core_name = "nestopia";
            break;
        case GAME_GEAR:
        case MASTER_SYSTEM:
        case SG1000:
            core_name = "gearsystem";
            break;
        case UNKNOWN:
        default:
            assert_not_reached ();
        }

        var platform_obj = PlatformRegister.get_register ().get_platform (platform);

        Game game;
        try {
            var parser = GameParser.create (platform_obj, file);

            parser.parse ();

            game = parser.create_game ();
        } catch (Error e) {
            critical ("Couldn't parse game: %s", e.message);
            return;
        }

        title = game.title;

        Hs.Core core = null;
        try {
            var register = CoreRegister.get_register ();
            var registrar = register.get_core_registrar (core_name);

            core = registrar.get_core (platform);
        } catch (Error e) {
            error ("Couldn't get core: %s", e.message);
        }

        runner = new Runner (core, game);
        view.runner = runner;

        runner.start ();
        runner.load_state ();

        platform_area.child = runner.create_header_widget ();
        platform_area.visible = platform_area.child != null;

        stack.visible_child_name = "game";
        view.grab_focus ();

        action_set_enabled ("game.reset", true);
        action_set_enabled ("game.save-state", true);
        action_set_enabled ("game.load-state", true);
    }

    protected override bool close_request () {
        if (runner != null) {
            runner.save_data ();
            runner.save_state ();
            runner.save_screenshot ();
            runner.stop ();
        }

        return Gdk.EVENT_PROPAGATE;
    }
}
