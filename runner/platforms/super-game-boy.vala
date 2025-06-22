// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
public class Highscore.SuperGameBoy.Server : PlatformServer {
    public async void set_bios_path (Hs.SuperGameBoyBios bios, string path) throws Error {
        var sgb_core = core as Hs.SuperGameBoyCore;
        sgb_core.set_bios_path (bios, path);
    }

    public async Hs.SuperGameBoyBios get_used_bios () throws Error {
        var sgb_core = core as Hs.SuperGameBoyCore;
        return sgb_core.get_used_bios ();
    }
}
