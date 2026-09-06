// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER
internal class Highscore.Nes.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async uint get_players () throws Error {
        var nes_core = core as Hs.NesCore;
        return nes_core.get_players ();
    }

    public async void set_accessory (Hs.NesAccessory accessory) throws Error {
        var nes_core = core as Hs.NesCore;
        nes_core.set_accessory (accessory);
    }
}
#else
internal interface Highscore.Nes.Proxy : Object {
    public abstract async uint get_players () throws Error;

    public abstract async void set_accessory (Hs.NesAccessory accessory) throws Error;
}
#endif
