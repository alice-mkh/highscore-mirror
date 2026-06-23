// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER_PROCESS
public class Highscore.GameBoy.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async void set_model (Hs.GameBoyModel model) throws Error {
        var gb_core = core as Hs.GameBoyCore;
        gb_core.set_model (model);
    }
}
#else
public interface Highscore.GameBoy.Proxy : Object {
    public abstract async void set_model (Hs.GameBoyModel model) throws Error;
}
#endif
