// This file is part of Highscore. License: GPL-3.0+.

[DBus (name = "app.drey.Highscore.Runner")]
public interface Highscore.MegaCd.Proxy : Object {
    public abstract async void set_bios_path (Hs.MegaCdBios type, string path) throws Error;
    public abstract async Hs.MegaCdBios get_used_bios () throws Error;
}
