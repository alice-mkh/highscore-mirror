// This file is part of Highscore. License: GPL-3.0+.

[DBus (name = "app.drey.Highscore.Runner")]
public class Highscore.MegaCd.Server : PlatformServer {
    public async void set_bios_path (Hs.MegaCdBios type, string path) throws Error {
        var mcd_core = core as Hs.MegaCdCore;
        mcd_core.set_bios_path (type, path);
    }

    public async Hs.MegaCdBios get_used_bios () throws Error {
        var mcd_core = core as Hs.MegaCdCore;
        return mcd_core.get_used_bios ();
    }
}
