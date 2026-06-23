// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER_PROCESS
public class Highscore.MegaDrive.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async uint get_players () throws Error {
        var md_core = core as Hs.MegaDriveCore;
        return md_core.get_players ();
    }
}
#else
public interface Highscore.MegaDrive.Proxy : Object {
    public abstract async uint get_players () throws Error;
}
#endif
