// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/window.ui")]
public class Highscore.Window : Adw.ApplicationWindow {
    [GtkChild]
    private unowned Adw.ToolbarView toolbar_view;

    private Core core;
    private CoreView view;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    construct {
        view = new CoreView ();
        toolbar_view.content = view;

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

            self.core.reset ();
        });

        install_action ("game.save-state", null, widget => {
            var self = widget as Window;

            self.core.save_state ();
        });

        install_action ("game.load-state", null, widget => {
            var self = widget as Window;

            self.core.load_state ();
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

        if (core != null) {
            core.save_state ();
            core.stop ();
            core = null;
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
            platform = GAME_BOY_ADVANCE;
        else if (mime_type == "application/x-gameboy-color-rom")
            platform = GAME_BOY_COLOR;
        else if (mime_type == "application/x-gameboy-rom")
            platform = GAME_BOY;
        else
            platform = Hs.Platform.UNKNOWN;

        core = new Core ("mgba", platform);
        view.core = core;

        core.load_rom (file);
        core.start ();
        core.load_state ();

        view.grab_focus ();

        action_set_enabled ("game.reset", true);
        action_set_enabled ("game.save-state", true);
        action_set_enabled ("game.load-state", true);
    }

    protected override bool close_request () {
        if (core != null)
            core.save_state ();

        return Gdk.EVENT_PROPAGATE;
    }
}
