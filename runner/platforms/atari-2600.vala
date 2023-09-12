// This file is part of Highscore. License: GPL-3.0+.

[DBus (name = "org.gnome.World.Highscore2.Runner")]
public class Highscore.Atari2600Server : PlatformServer {
    public async Hs.Atari2600Controller get_left_controller () throws Error {
        var atari_core = core as Hs.Atari2600Core;
        return atari_core.get_left_controller ();
    }

    public async Hs.Atari2600Controller get_right_controller () throws Error {
        var atari_core = core as Hs.Atari2600Core;
        return atari_core.get_right_controller ();
    }
}
