// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.FlatpakUtils {
    internal bool is_flatpak () {
        var file = File.new_for_path ("/.flatpak-info");

        return file.query_exists (null);
    }

    internal async void show_extension (Gtk.Window window, string extension) throws Error {
        var uri = "appstream://%s".printf (Config.APPLICATION_ID);
        var launcher = new Gtk.UriLauncher (uri);

        try {
            yield launcher.launch (window, null);
        } catch (Error e) {
            if (e.matches (Gtk.DialogError.quark (), Gtk.DialogError.CANCELLED) ||
                e.matches (Gtk.DialogError.quark (), Gtk.DialogError.DISMISSED)) {
                return;
            }

            critical ("Failed to launch URI %s: %s", uri, e.message);

            throw e;
        }
    }
}
