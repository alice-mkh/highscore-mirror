// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER_PROCESS
public class Highscore.PlayStation.Server : PlatformServer {
    public signal void dualshock_mode_changed (uint player);

    public Server (Runner runner) {
        Object (runner: runner);
    }

    construct {
        var psx_core = core as Hs.PlayStationCore;
        psx_core.dualshock_mode_changed.connect (player => {
            dualshock_mode_changed (player);
        });
    }

    public async uint get_players () throws Error {
        var psx_core = core as Hs.PlayStationCore;
        return psx_core.get_players ();
    }

    public async Hs.PlayStationDualShockMode get_dualshock_mode (uint player) throws Error {
        var psx_core = core as Hs.PlayStationCore;
        return psx_core.get_dualshock_mode (player);
    }

    public async bool set_dualshock_mode (uint player, Hs.PlayStationDualShockMode mode) throws Error {
        var psx_core = core as Hs.PlayStationCore;
        return psx_core.set_dualshock_mode (player, mode);
    }
}
#else
public interface Highscore.PlayStation.Proxy : Object {
    public signal void dualshock_mode_changed (uint player);
    public abstract async uint get_players () throws Error;
    public abstract async Hs.PlayStationDualShockMode get_dualshock_mode (uint player) throws Error;
    public abstract async bool set_dualshock_mode (uint player, Hs.PlayStationDualShockMode mode) throws Error;
}
#endif
