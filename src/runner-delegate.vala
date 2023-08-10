// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.RunnerDelegate : Object {
    public unowned Runner runner { get; construct; }

    public virtual bool uses_pointer { get; }
    public virtual Gdk.Cursor? cursor { get; }

    protected override void constructed () {
        base.constructed ();

        assert (runner != null);
    }

    public virtual void setup () {}

    public virtual void start () {}

    public virtual bool key_pressed (int keycode) {
        return false;
    }

    public virtual void key_released (int keycode) {}

    public virtual bool drag_begin (double x, double y) {
        return false;
    }

    public virtual void drag_update (double x, double y) {}
    public virtual void drag_end (double x, double y) {}

    public virtual Gtk.Widget? create_header_widget () {
        return null;
    }
}
