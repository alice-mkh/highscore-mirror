// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/window.ui")]
public class Highscore.Window : Adw.ApplicationWindow {
    [GtkChild]
    private unowned Adw.NavigationView nav_view;
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Adw.StatusPage empty_page;
    [GtkChild]
    private unowned Adw.StatusPage error_page;

    private DisplayView? display_view;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    construct {
        empty_page.icon_name = @"$(Config.APPLICATION_ID)-symbolic";
    }

    static construct {
        install_action ("game.open", null, widget => {
            var self = widget as Window;

            self.open_game.begin ();
        });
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
            stack.visible_child_name = "error";
            return;
        }

        if (file == null)
            return;

        yield run_game (file);
    }

    public async void run_game (File file) {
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
            stack.visible_child_name = "error";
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
                stack.visible_child_name = "error";
                return;
            }
        }

        if (game == null) {
            error_page.title = _("Unable to run the game");
            error_page.description = _("No matching platform found");
            stack.visible_child_name = "error";
            return;
        }

        display_view = new DisplayView (game);
        display_view.hidden.connect (() => {
            display_view = null;
            title = _("Highscore");
        });

        bind_property ("is-active", display_view, "is-toplevel-active", SYNC_CREATE);
        display_view.bind_property ("window-title", this, "title", SYNC_CREATE);

        nav_view.push (display_view);

        stack.visible_child_name = "empty";

        display_view.start_game.begin ();
    }
}
