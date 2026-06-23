// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER_PROCESS
public class Highscore.NintendoDs.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async void set_lid_closed (bool closed) throws Error {
        var ds_core = core as Hs.NintendoDsCore;
        ds_core.set_lid_closed (closed);
    }
}
#else
public interface Highscore.NintendoDs.Proxy : Object {
    public abstract async void set_lid_closed (bool closed) throws Error;
}
#endif
