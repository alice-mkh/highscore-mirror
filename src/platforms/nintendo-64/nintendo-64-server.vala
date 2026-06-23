// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER_PROCESS
public class Highscore.Nintendo64.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async uint get_players () throws Error {
        var n64_core = core as Hs.Nintendo64Core;
        return n64_core.get_players ();
    }

    public async void set_controller (uint player, bool present, Hs.Nintendo64Pak pak) throws Error {
        var n64_core = core as Hs.Nintendo64Core;
        n64_core.set_controller (player, present, pak);
    }

    public async void set_emulation_mode (Hs.Nintendo64EmulationMode mode) throws Error {
        var n64_core = core as Hs.Nintendo64Core;
        n64_core.set_emulation_mode (mode);
    }
}
#else
public interface Highscore.Nintendo64.Proxy : Object {
    public abstract async uint get_players () throws Error;

    public abstract async void set_controller (uint player, bool present, Hs.Nintendo64Pak pak) throws Error;

    public abstract async void set_emulation_mode (Hs.Nintendo64EmulationMode mode) throws Error;
}
#endif
