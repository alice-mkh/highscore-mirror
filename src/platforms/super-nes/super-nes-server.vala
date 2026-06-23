// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER_PROCESS
public class Highscore.SuperNes.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async void set_accessory (Hs.SuperNesAccessory accessory) throws Error {
        var snes_core = core as Hs.SuperNesCore;
        snes_core.set_accessory (accessory);
    }
}
#else
public interface Highscore.SuperNes.Proxy : Object {
    public abstract async void set_accessory (Hs.SuperNesAccessory accessory) throws Error;
}
#endif
