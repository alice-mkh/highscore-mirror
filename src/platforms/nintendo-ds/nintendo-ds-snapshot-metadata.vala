// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.NintendoDs.SnapshotMetadata : SnapshotPlatformMetadata {
    public bool lid_closed { get; set; }

    public override void load (KeyFile keyfile) {
        try {
            lid_closed = keyfile.get_boolean ("Nintendo DS", "Lid Closed");
        } catch (Error e) {
            lid_closed = false;
        }
    }

    public override void save (KeyFile keyfile) {
        keyfile.set_boolean ("Nintendo DS", "Lid Closed", lid_closed);
    }
}
