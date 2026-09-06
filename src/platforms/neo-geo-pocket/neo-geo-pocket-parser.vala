// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.NeoGeoPocket.Parser : GameParser {
    public Parser (Highscore.Platform platform, File file) {
        base (platform, file);
    }

    public override bool parse () throws Error {
        return true;
    }

    public override GameMetadata? get_metadata () throws Error {
        return new Metadata ();
    }
}
