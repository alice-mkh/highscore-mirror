// This file is part of Highscore. License: GPL-3.0-or-later

[DBus (name = "app.drey.Highscore.Runner")]
#if RUNNER_PROCESS
public class Highscore.MasterSystem.Server : PlatformServer {
    public Server (Runner runner) {
        Object (runner: runner);
    }

    public async uint get_players () throws Error {
        var sms_core = core as Hs.MasterSystemCore;
        return sms_core.get_players ();
    }

    public async void set_enable_fm_audio (bool enable_fm_audio) throws Error {
        var sms_core = core as Hs.MasterSystemCore;
        sms_core.set_enable_fm_audio (enable_fm_audio);
    }

    public async void set_accessory (Hs.MasterSystemAccessory accessory) throws Error {
        var sms_core = core as Hs.MasterSystemCore;
        sms_core.set_accessory (accessory);
    }
}
#else
public interface Highscore.MasterSystem.Proxy : Object {
    public abstract async uint get_players () throws Error;
    public abstract async void set_enable_fm_audio (bool enable_fm_audio) throws Error;
    public abstract async void set_accessory (Hs.MasterSystemAccessory accessory) throws Error;
}
#endif
