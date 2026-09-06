// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.PcEngine.SnapshotMetadata : SnapshotPlatformMetadata {
    public int is_sgx { get; set; default = -1; }

    public override void load (KeyFile keyfile) {
        try {
            is_sgx = keyfile.get_boolean ("PC Engine", "SuperGrafx") ? 1 : 0;
        } catch (Error e) {
            is_sgx = -1;
        }
    }

    public override void save (KeyFile keyfile) {
        if (is_sgx >= 0)
            keyfile.set_boolean ("PC Engine", "SuperGrafx", is_sgx == 1);
    }
}
