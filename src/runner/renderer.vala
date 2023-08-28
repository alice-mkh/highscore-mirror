// This file is part of Highscore. License: GPL-3.0+.

public interface Highscore.Renderer : Object {
    public abstract Gdk.Texture? run_frame ();

    public abstract bool is_flipped ();
}
