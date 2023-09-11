// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Screen : Object {
    public enum CursorType {
        DEFAULT,
        CROSSHAIR,
    }

    public delegate void ScreenSnapshotFunc (
        Gtk.Snapshot snapshot,
        Gdk.Texture texture,
        Gsk.ScalingFilter filter,
        Graphene.Rect rect
    );

    public int id { get; construct; }
    public Graphene.Rect? area { get; construct; }
    public CursorType cursor { get; set; }

    private unowned ScreenSnapshotFunc? snapshot_func;

    public Screen (int id, Graphene.Rect? area) {
        Object (id: id, area: area);
    }

    public void set_snapshot_func (ScreenSnapshotFunc? func) {
        snapshot_func = func;
    }

    public unowned ScreenSnapshotFunc? get_snapshot_func () {
        return snapshot_func;
    }
}
