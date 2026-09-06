// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.GameBoy.RunnerDelegate : Highscore.RunnerDelegate {
    private const uint PRINT_WIDTH = 160;

    public Hs.GameBoyModel model { get; private set; }

    private Settings settings;
    private PrinterPopup? printer_popup;
    private Array<uint8>? print_buffer;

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

        if (printer_popup != null)
            printer_popup.dismissed ();
    }

    public override async void before_load_state (SnapshotPlatformMetadata? metadata) throws Error {
        var platform_metadata = metadata as SnapshotMetadata;

        model = platform_metadata.model;

        var proxy = runner.get_platform_proxy (GAME_BOY) as Proxy;
        yield proxy.set_model (model);
        yield setup_printer ();

        if (printer_popup != null)
            printer_popup.dismissed ();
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

    private void print_started_cb (uint8[] data, uint top_margin, uint bottom_margin, uint exposure) {
        if (print_buffer == null)
            print_buffer = new Array<uint8> ();

        uint pos = print_buffer.length;
        uint size = data.length + PRINT_WIDTH * (top_margin + bottom_margin);
        print_buffer.set_size (pos + size);

        Posix.memset (& ((uint8[]) print_buffer.data)[pos], 0xFF, PRINT_WIDTH * top_margin);
        pos += PRINT_WIDTH * top_margin;

        double floor = Adw.lerp (0x40, 0x0, exposure / 127.0);

        for (int i = 0; i < data.length; i++) {
            double brightness = data[i] / 255.0;
            uint8 color = (uint8) Math.round (Adw.lerp (floor, 0xFF, brightness));
            color = color.clamp (0, 0xFF);

            ((uint8[]) print_buffer.data)[pos + i] = color;
        }

        pos += data.length;

        Posix.memset (& ((uint8[]) print_buffer.data)[pos], 0xFF, PRINT_WIDTH * bottom_margin);

        var bytes = new Bytes (print_buffer.data);
        uint height = print_buffer.length / PRINT_WIDTH;
        var print = new Gdk.MemoryTexture (
            (int) PRINT_WIDTH, (int) height, G8, bytes, PRINT_WIDTH
        );

        if (printer_popup != null) {
            printer_popup.texture = print;
        } else {
            printer_popup = new PrinterPopup (runner, print);
            runner.show_notification (printer_popup);

            printer_popup.clicked.connect (() => {
                printer_popup = null;
                print_buffer = null;
            });

            printer_popup.dismissed.connect (() => {
                printer_popup = null;
                print_buffer = null;
            });
        }

        printer_popup.start_printing ();
    }

    private void print_done_cb () {
        if (printer_popup == null)
            return;

        printer_popup.done ();
    }
}
