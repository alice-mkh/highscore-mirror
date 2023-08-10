// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.RunnerDelegate : Object {
    public unowned Runner runner { get; construct; }

    public virtual bool uses_pointer { get; }
    public virtual Gdk.Cursor? cursor { get; }

    protected override void constructed () {
        base.constructed ();

        assert (runner != null);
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

    public static RunnerDelegate create (Runner runner) {
        var platform = PlatformRegister.get_register ().get_platform (runner.platform);
        var type = platform.runner_delegate_type;

        if (type == Type.NONE) {
            platform = PlatformRegister.get_register ().get_platform (
                runner.platform.get_base_platform ()
            );

            type = platform.runner_delegate_type;
        }

        if (type == Type.NONE)
            type = typeof (RunnerDelegate);

        return Object.new (type, runner: runner) as RunnerDelegate;
    }
}
