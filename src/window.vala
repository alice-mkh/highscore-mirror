// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/window.ui")]
public class Highscore.Window : Adw.ApplicationWindow {
    [GtkChild]
    private unowned Adw.ToolbarView toolbar_view;
    [GtkChild]
    private unowned Adw.HeaderBar header_bar;

    private CoreView view;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    construct {
        action_set_enabled ("game.reset", false);
    }

    static construct {
        install_action ("game.open", null, widget => {
            var self = widget as Window;

            self.open_game.begin ();
        });

        install_action ("game.reset", null, widget => {
            var self = widget as Window;

            self.view.reset ();
        });

        install_action ("game.save-state", null, widget => {
            var self = widget as Window;

            self.view.save_state ();
        });

        install_action ("game.load-state", null, widget => {
            var self = widget as Window;

            self.view.load_state ();
        });
    }

    private async void open_game () {
        var dialog = new Gtk.FileDialog ();
        File? file = null;

        try {
            file = yield dialog.open (this, null);
        } catch (Gtk.DialogError e) {
            return;
        } catch (Error e) {
            critical ("Couldn't open file: %s", e.message);
        }

        if (file == null)
            return;

        if (view != null) {
            view.save_state ();
            view.stop ();
            view = null;
            toolbar_view.content = null;
        }

        title = Filename.get_title (file);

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

        if (mime_type == "application/x-gba-rom")
            platform = Hs.Platform.GBA;
        else if (mime_type == "application/x-gameboy-color-rom")
            platform = Hs.Platform.GBC;
        else if (mime_type == "application/x-gameboy-rom")
            platform = Hs.Platform.GB;
        else
            platform = Hs.Platform.UNKNOWN;

        view = new CoreView ("mgba", platform);
        toolbar_view.content = view;
        toolbar_view.top_bar_style = RAISED;
        header_bar.show_title = true;

        view.load_rom (file);
        view.start ();

        view.load_state ();

        view.grab_focus ();

        action_set_enabled ("game.reset", true);
    }

    protected override bool close_request () {
        if (view != null)
            view.save_state ();

        return Gdk.EVENT_PROPAGATE;
    }
}
