// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
public interface Highscore.SuperGameBoy.Proxy : Object {
    public abstract async void set_bios_path (Hs.SuperGameBoyBios type, string path) throws Error;
    public abstract async Hs.SuperGameBoyBios get_used_bios () throws Error;
}
