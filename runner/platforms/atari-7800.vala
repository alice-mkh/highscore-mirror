// This file is part of Highscore. License: GPL-3.0+.

[DBus (name = "org.gnome.World.Highscore2.Runner")]
public class Highscore.Atari7800Server : PlatformServer {
    public async Hs.Atari7800Controller get_controller (uint player) throws Error {
        var atari_core = core as Hs.Atari7800Core;
        return atari_core.get_controller (player);
    }

    public async Hs.Atari7800Difficulty get_default_difficulty (uint player) throws Error {
        var atari_core = core as Hs.Atari7800Core;
        return atari_core.get_default_difficulty (player);
    }
}
