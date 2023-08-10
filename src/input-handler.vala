// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.InputHandler : Object {
    public Hs.Core core { get; construct; }

    public virtual bool uses_pointer { get; }
    public virtual Gdk.Cursor? cursor { get; }

    protected override void constructed () {
        base.constructed ();

        assert (core != null);
    }

    public virtual void start () {
    }

    public virtual int map_key_to_button (int keycode) {
        return -1;
    }

    public virtual bool drag_begin (double x, double y) {
        return false;
    }

    public virtual void drag_update (double x, double y) {}
    public virtual void drag_end (double x, double y) {}

    public static InputHandler create (Core core) {
        var hs_core = core.get_core ();
        var platform = PlatformRegister.get_register ().get_platform (hs_core.platform);
        var type = platform.input_handler_type;

        if (type == Type.NONE) {
            platform = PlatformRegister.get_register ().get_platform (
                hs_core.platform.get_base_platform ()
            );

            type = platform.input_handler_type;
        }

        if (type == Type.NONE)
            type = typeof (InputHandler);

        return Object.new (type, core: hs_core) as InputHandler;
    }
}
