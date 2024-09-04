// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
public class Highscore.PlayStation.Server : PlatformServer {
    public async void set_bios_path (Hs.PlayStationBios bios, string path) throws Error {
        var psx_core = core as Hs.PlayStationCore;
        psx_core.set_bios_path (bios, path);
    }
}
