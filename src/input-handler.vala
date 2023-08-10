// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.InputHandler : Object {
    public Hs.Core core { get; construct; }

    public virtual int map_key_to_button (int keycode) {
        return -1;
    }
}
