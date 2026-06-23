// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER_PROCESS
public class Highscore.Nes.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async uint get_players () throws Error {
        var nes_core = core as Hs.NesCore;
        return nes_core.get_players ();
    }
}
#else
public interface Highscore.Nes.Proxy : Object {
    public abstract async uint get_players () throws Error;
}
#endif
