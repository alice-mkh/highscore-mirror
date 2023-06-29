// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/window.ui")]
public class Highscore.Window : Adw.ApplicationWindow {
    [GtkChild]
    private unowned Adw.ToolbarView toolbar_view;

    private CoreView view;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    construct {
    }

    static construct {
        install_action ("game.open", null, widget => {
            var self = widget as Window;

            self.open_game.begin ();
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

        view = new CoreView ("mgba");
        toolbar_view.content = view;

        view.load_rom (file);
        view.start ();
    }
}
