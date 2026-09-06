// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GameBoy.PrinterPopup : Highscore.NotificationPopup {
    public unowned Runner runner { get; construct; }
    public Gdk.Texture texture { get; set; }

    private File? file;
    private bool saved;
    private bool opening;

    public PrinterPopup (Runner runner, Gdk.Texture texture) {
        Object (runner: runner, texture: texture);
    }

    construct {
        icon_name = "image-x-generic-symbolic";
        title = _("Game Boy Printer");
        auto_dismiss = false;

        clicked.connect (() => {
            open_print.begin ();
        });
    }

    private async File select_destination () throws Error {
        var prints_dir = File.new_build_filename (
            Environment.get_user_special_dir (PICTURES),
            "Highscore",
            _("Prints")
        );

        var current_time = new DateTime.now_local ();
        var time_string = current_time.format ("%Y-%m-%d-%H-%M-%S");
        var file_basename = @"$(runner.game.title) - $time_string.png";

        if (prints_dir.query_exists ()) {
            var info = yield prints_dir.query_info_async (
                FileAttribute.STANDARD_TYPE,
                NONE
            );
            var file_type = info.get_file_type ();

            if (unlikely (file_type != DIRECTORY)) {
                throw new ScreenshotError.NOT_A_DIRECTORY (
                    "Destination is not a folder"
                );
            }
        } else {
            prints_dir.make_directory_with_parents ();
        }

        return FileUtils.get_file_with_unique_name (prints_dir, file_basename);
    }

    public void start_printing () {
        loading = true;
        activatable = false;
        description = _("Printing…");
        saved = false;

        save.begin ();
    }

    public void done () {
        loading = false;
        activatable = true;
        description = _("Click to open");
    }

    private async void save () {
        try {
            if (file == null)
                file = yield select_destination ();

            var downloader = new Gdk.TextureDownloader (texture);
            downloader.set_format (G8);

            size_t stride;
            var bytes = downloader.download_bytes (out stride);

            var creator = new Gly.Creator ("image/png");
            creator.add_frame (texture.width, texture.height, G8, bytes);

            var image = yield creator.create_async (null);
            var encoded_bytes = image.get_data ();

            yield file.replace_contents_bytes_async (
                encoded_bytes, null, false, REPLACE_DESTINATION, null, null
            );

            saved = true;

            if (opening)
                yield open_print ();
        } catch (Error e) {
            runner.show_toast (new Adw.Toast.format (
                _("Failed to save print: %s"),
                e.message
            ));

            dismissed ();
        }
    }

    private async void open_print () {
        if (!saved) {
            opening = true;
            return;
        }

        if (unlikely (file == null))
            return;

        var launcher = new Gtk.FileLauncher (file) {
            always_ask = false,
        };

        var root = get_root () as Gtk.Window;

        try {
            yield launcher.launch (root, null);
        } catch (Error e) {
            if (e.matches (Gtk.DialogError.quark (), Gtk.DialogError.CANCELLED) ||
                e.matches (Gtk.DialogError.quark (), Gtk.DialogError.DISMISSED)) {
                return;
            }

            runner.show_toast (new Adw.Toast.format (
                _("Failed to open print: %s"), e.message)
            );
        }
    }
}
