// This file is part of Highscore. License: GPL-3.0+.

[DBus (name = "org.gnome.World.Highscore2.Runner")]
public interface Highscore.Atari2600Proxy : Object {
    public abstract async Hs.Atari2600Controller get_left_controller () throws Error;
    public abstract async Hs.Atari2600Controller get_right_controller () throws Error;
}
