// This file is part of Highscore. License: GPL-3.0-or-later

// Don't do any of the checks we do for NES ROMs
internal class Highscore.Fds.Parser : GameParser {
    public Parser (Highscore.Platform platform, File file) {
        base (platform, file);
    }

    public override GameMetadata? get_metadata () throws Error {
        return new Nes.Metadata (FAMICOM, NONE);
    }
}
