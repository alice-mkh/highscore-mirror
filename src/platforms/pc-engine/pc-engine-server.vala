// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER
internal class Highscore.PcEngine.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async void set_enable_supergrafx (bool enable_supergrafx) throws Error {
        var pce_core = core as Hs.PcEngineCore;

        pce_core.set_enable_supergrafx (enable_supergrafx);
    }

    public async uint get_players () throws Error {
        var pce_core = core as Hs.PcEngineCore;
        return pce_core.get_players ();
    }
}
#else
internal interface Highscore.PcEngine.Proxy : Object {
    public abstract async uint get_players () throws Error;
    public abstract async void set_enable_supergrafx (bool enable_supergrafx) throws Error;
}
#endif
