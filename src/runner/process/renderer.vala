// This file is part of Highscore. License: GPL-3.0-or-later

internal interface Highscore.Renderer : Object {
    public abstract void start_frame (int which);
    public abstract bool end_frame (int frame_number, int next_buffer);

    public abstract Colorburst get_colorburst ();
}
