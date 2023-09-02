// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.RunnerDelegate : Object {
    public unowned Runner runner { get; construct; }

    protected override void constructed () {
        base.constructed ();

        assert (runner != null);
    }

    public virtual async void before_load () throws Error {}
    public virtual async void after_load () throws Error {}
    public virtual async void before_reset () throws Error {}
    public virtual async void after_reset () throws Error {}
    public virtual async void load_state (KeyFile metadata) throws Error {}
    public virtual async void save_state (KeyFile metadata) throws Error {}
    public virtual async void pause () {}
    public virtual async void resume () {}

    public virtual void gamepad_button_pressed (Gamepad gamepad, Gamepad.Button button) {}
    public virtual void gamepad_button_released (Gamepad gamepad, Gamepad.Button button) {}
    public virtual void gamepad_analog_moved (Gamepad gamepad, Gamepad.Analog analog, double x, double y) {}

    public virtual bool key_pressed (int keycode) {
        return false;
    }

    public virtual void key_released (int keycode) {}

    public virtual bool drag_begin (double x, double y) {
        return false;
    }

    public virtual void drag_update (double x, double y) {}
    public virtual void drag_end (double x, double y) {}

    public virtual void snapshot_frame (
        Gtk.Snapshot snapshot,
        Gdk.Texture texture,
        Gsk.ScalingFilter filter,
        Graphene.Rect rect
    ) {
        snapshot.append_scaled_texture (texture, filter, rect);
    }

    public virtual float get_texture_width_multiplier () {
        return 1;
    }

    public virtual float get_texture_height_multiplier () {
        return 1;
    }

    public virtual Gtk.Widget? get_header_widget () {
        return null;
    }
}
