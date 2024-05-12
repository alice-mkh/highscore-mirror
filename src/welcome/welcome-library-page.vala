// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/welcome/welcome-library-page.ui")]
public class Highscore.WelcomeLibraryPage : WelcomePage {
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Gtk.ProgressBar progress;
    [GtkChild]
    private unowned Gtk.Label progress_label;
    [GtkChild]
    private unowned Adw.StatusPage done_page;

    private uint n_games;

    construct {
        block_next = true;
    }

    static construct {
        install_action ("welcome.select-library-dir", null, widget => {
            var page = widget as WelcomeLibraryPage;

            page.select_library_folder.begin ();
        });
    }

    private async void select_library_folder () {
        var dialog = new Gtk.FileDialog () {
            title = _("Select Library Folder"),
            modal = true,
        };

        File folder = null;

        var window = get_root () as Gtk.Window;

        try {
            folder = yield dialog.select_folder (window, null);
        } catch (Gtk.DialogError e) {
            return;
        } catch (Error e) {
            critical ("Failed to select library folder: %s", e.message);
            return;
        }

        block_prev = true;

        var settings = new Settings ("org.gnome.World.Highscore2");

        settings.set_string ("library-dir", folder.get_path ());

        stack.visible_child_name = "progress";

        var library = Library.get_instance ();

        update_scan_progress (0, 0);

        yield library.rescan (update_scan_progress);

        done_page.description = _("Found %u games").printf (n_games);
        stack.visible_child_name = "done";

        block_next = false;
        block_prev = false;
    }

    private void update_scan_progress (uint n_games, double scan_progress) {
        progress_label.label = ngettext (
            "Found %u game",
            "Found %u games",
            n_games
        ).printf (n_games);

        progress.fraction = scan_progress;
        this.n_games = n_games;
    }
}
