// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.FirmwareList : Object {
    public Hs.Platform platform { get; protected set; }

    private Firmware[] firmware;

    public signal void changed (Firmware firmware);

    construct {
        firmware = {};
    }

    public Firmware[] list_firmware () {
        return firmware;
    }

    public Firmware? get_firmware (string id) {
        foreach (var f in firmware) {
            if (f.id == id)
                return f;
        }
        return null;
    }

    protected void add_firmware (Firmware firmware) {
        this.firmware += firmware;

        firmware.changed.connect (() => changed (firmware));
    }

    public void check () throws Error {
        foreach (var f in firmware)
            f.check ();
    }

    public bool matches (string? md5, string? sha512) {
        assert (md5 != null || sha512 != null);

        foreach (var f in firmware) {
            if (f.matches (md5, sha512))
                return true;
        }

        return false;
    }

    public virtual async void load (string id, File file, Runner runner) throws Error {}

    public virtual async Firmware[] get_used_firmware (Runner runner) throws Error {
        return firmware;
    }
}
