// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER_PROCESS
public class Highscore.SegaSaturn.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async uint get_players () throws Error {
        var saturn_core = core as Hs.SegaSaturnCore;
        return saturn_core.get_players ();
    }

    public async void set_controller (uint player, Hs.SegaSaturnController controller) throws Error {
        var saturn_core = core as Hs.SegaSaturnCore;
        saturn_core.set_controller (player, controller);
    }
}
#else
public interface Highscore.SegaSaturn.Proxy : Object {
    public abstract async uint get_players () throws Error;
    public abstract async void set_controller (uint player, Hs.SegaSaturnController controller) throws Error;
}
#endif
