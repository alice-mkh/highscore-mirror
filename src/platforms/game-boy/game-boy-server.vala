// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER
internal class Highscore.GameBoy.Server : PlatformServer {
    public signal void print_started (uint8[] data, uint top_margin, uint bottom_margin, uint exposure);
    public signal void print_done ();

    public Server (Runner runner) {
        Object (runner: runner);
    }

    construct {
        var gb_core = core as Hs.GameBoyCore;
        gb_core.print_started.connect ((bytes, top_margin, bottom_margin, exposure) => {
            print_started (bytes.get_data (), top_margin, bottom_margin, exposure);
        });
        gb_core.print_done.connect (() => {
            print_done ();
        });
    }

    public async void set_model (Hs.GameBoyModel model) throws Error {
        var gb_core = core as Hs.GameBoyCore;
        gb_core.set_model (model);
    }

    public async void set_accessory (Hs.GameBoyAccessory accessory) throws Error {
        var gb_core = core as Hs.GameBoyCore;
        gb_core.set_accessory (accessory);
    }
}
#else
internal interface Highscore.GameBoy.Proxy : Object {
    public signal void print_started (uint8[] data, uint top_margin, uint bottom_margin, uint exposure);
    public signal void print_done ();

    public abstract async void set_model (Hs.GameBoyModel model) throws Error;

    public abstract async void set_accessory (Hs.GameBoyAccessory accessory) throws Error;
}
#endif
