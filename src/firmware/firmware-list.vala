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

    public Firmware? get_firmware (uint id) {
        foreach (var f in firmware) {
            if (f.id == id)
                return f;
        }
        return null;
    }

    protected void add_firmware (Firmware firmware) {
        this.firmware += firmware;

        firmware.platform = platform;

        firmware.changed.connect (firmware_changed_cb);
    }

    private void firmware_changed_cb (Firmware f) {
        changed (f);
    }

    public bool matches (string md5, string sha512) {
        foreach (var f in firmware) {
            if (f.matches (md5, sha512))
                return true;
        }

        return false;
    }

    public bool matches_md5 (string md5) {
        foreach (var f in firmware) {
            if (f.matches_md5 (md5))
                return true;
        }

        return false;
    }
}
