// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoy.RunnerDelegate : Highscore.RunnerDelegate {
    public Hs.GameBoyModel model { get; private set; }

    private Settings settings;
    private Gdk.Texture? print;
    private NotificationPopup? print_popup;

    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    construct {
        settings = runner.game.get_settings ().get_platform (GAME_BOY);

        if (settings.get_user_value ("model") == null) {
            var metadata = runner.game.metadata as Metadata;
            var model = metadata.get_default_model ();
            settings.set_string ("model", Model.to_string (model));
        }

        runner.set_rumble_enabled (0, true);
    }

    public override async void before_load () throws Error {
        if (!runner.load_on_startup) {
            yield reset_model ();
            yield setup_printer ();
        }

        var proxy = runner.get_platform_proxy (GAME_BOY) as Proxy;
        proxy.print_started.connect (print_started_cb);
        proxy.print_done.connect (print_done_cb);
    }

    public override async void before_reset (bool hard) throws Error {
        if (hard)
            yield reset_model ();

        cancel_print ();
    }

    public override async void before_load_state (SnapshotPlatformMetadata? metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        model = platform_metadata.model;

        var proxy = runner.get_platform_proxy (GAME_BOY) as Proxy;
        yield proxy.set_model (model);
        yield setup_printer ();

        cancel_print ();
    }

    public override async void save_state (SnapshotPlatformMetadata metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        platform_metadata.model = model;
    }

    private async void reset_model () throws Error {
        var proxy = runner.get_platform_proxy (GAME_BOY) as Proxy;
        bool model_set = settings.get_user_value ("model") != null;

        if (model_set) {
            var model_str = settings.get_string ("model");
            model = Model.from_string (model_str);
        } else {
            var metadata = runner.game.metadata as Metadata;
            model = metadata.get_default_model ();
        }

        yield proxy.set_model (model);
    }

    private async void setup_printer () throws Error {
        var proxy = runner.get_platform_proxy (GAME_BOY) as Proxy;

        yield proxy.set_accessory (PRINTER);
    }

    private void print_started_cb (uint8[] data, uint width, uint height) {
        var bytes = new Bytes (data);
        print = new Gdk.MemoryTexture ((int) width, (int) height, G8, bytes, width);

        if (print_popup != null)
            print_popup.dismissed ();

        print_popup = new NotificationPopup (
            "device-printer-symbolic", _("Game Boy Printer"), _("Printing…")
        ) {
            loading = true,
            activatable = false,
        };

        runner.show_notification (print_popup);
    }

    private void print_done_cb () {
        if (print == null)
            return;

        finish_print.begin ();
    }

    private async void finish_print () {
        File file;

        try {
            file = yield Print.save (runner.game, print);
        } catch (Error e) {
            runner.show_toast (new Adw.Toast.format (
                _("Failed to save print: %s"),
                e.message
            ));

            print = null;
            print_popup.dismissed ();
            print_popup = null;

            return;
        }

        print = null;

        var popup = print_popup;

        print_popup.loading = false;
        print_popup.activatable = true;
        print_popup.description = _("Click to open");
        print_popup.clicked.connect (() => {
            open_print.begin (popup, file);
        });
        print_popup = null;
    }

    private async void open_print (Gtk.Widget widget, File print) {
        var launcher = new Gtk.FileLauncher (print) {
            always_ask = false,
        };

        var root = widget.get_root () as Gtk.Window;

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

    private void cancel_print () {
        if (print_popup != null)
            print_popup.dismissed ();

        print_popup = null;
        print = null;
    }
}
