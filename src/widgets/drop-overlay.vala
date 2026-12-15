// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/widgets/drop-overlay.ui")]
public class Highscore.DropOverlay : Gtk.Widget {
    public signal bool drop (Gdk.FileList list);

    [GtkChild]
    private unowned Gtk.Overlay overlay;
    [GtkChild]
    private unowned Gtk.Revealer revealer;
    [GtkChild]
    private unowned Gtk.DropTarget target;

    public Gtk.Widget? child {
        get { return overlay.child; }
        set { overlay.child = value; }
    }

    private bool _enabled = true;
    public bool enabled {
        get { return _enabled; }
        set {
            if (enabled == value)
                return;

            _enabled = value;

            if (enabled)
                target.propagation_phase = BUBBLE;
            else
                target.propagation_phase = NONE;
        }
    }

    public string title { get; set; default = ""; }
    public string icon_name { get; set; default = ""; }

    static construct {
        set_layout_manager_type (typeof (Gtk.BinLayout));
        set_css_name ("drop-overlay");
    }

    protected override void dispose () {
        if (overlay != null)
            overlay.unparent ();

        base.dispose ();
    }

    [GtkCallback]
    private bool drop_cb (Value value, double x, double y) {
        var list = (Gdk.FileList) value.get_boxed ();

        return drop (list);
    }

    [GtkCallback]
    private void notify_current_drop_cb () {
        revealer.reveal_child = target.current_drop != null;
    }
}
