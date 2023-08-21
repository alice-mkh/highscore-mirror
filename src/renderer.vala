// This file is part of Highscore. License: GPL-3.0+.

public interface Highscore.Renderer : Object {
    public signal void invalidated ();

    public abstract void run_frame ();

    public abstract Gdk.Texture get_texture ();

    public abstract bool is_flipped ();
}
