// This file is part of Highscore. License: GPL-3.0-or-later

internal abstract class Highscore.SnapshotPlatformMetadata : Object {
    public abstract void load (KeyFile keyfile);
    public abstract void save (KeyFile keyfile);
}
