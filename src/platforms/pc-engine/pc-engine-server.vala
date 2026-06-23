// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER_PROCESS
public class Highscore.PcEngine.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async uint get_players () throws Error {
        var pce_core = core as Hs.PcEngineCore;
        return pce_core.get_players ();
    }
}
#else
public interface Highscore.PcEngine.Proxy : Object {
    public abstract async uint get_players () throws Error;
}
#endif
