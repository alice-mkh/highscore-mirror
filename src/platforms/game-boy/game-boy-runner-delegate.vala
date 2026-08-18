// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameBoy.RunnerDelegate : Highscore.RunnerDelegate {
    public Hs.GameBoyModel model { get; private set; }

    private Settings settings;
    private PrinterPopup? printer_popup;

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

        if (printer_popup != null) {
            printer_popup.dismissed ();
            printer_popup = null;
        }
    }

    public override async void before_load_state (SnapshotPlatformMetadata? metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        model = platform_metadata.model;

        var proxy = runner.get_platform_proxy (GAME_BOY) as Proxy;
        yield proxy.set_model (model);
        yield setup_printer ();

        if (printer_popup != null) {
            printer_popup.dismissed ();
            printer_popup = null;
        }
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
        var print = new Gdk.MemoryTexture ((int) width, (int) height, G8, bytes, width);

        if (printer_popup != null)
            printer_popup.dismissed ();

        printer_popup = new PrinterPopup (runner, print);
        runner.show_notification (printer_popup);
    }

    private void print_done_cb () {
        printer_popup.done ();
    }
}
