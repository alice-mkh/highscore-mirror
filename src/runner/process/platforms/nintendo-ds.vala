// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
public class Highscore.NintendoDs.Server : PlatformServer {
    public async void set_lid_closed (bool closed) throws Error {
        var ds_core = core as Hs.NintendoDsCore;
        ds_core.set_lid_closed (closed);
    }
}
