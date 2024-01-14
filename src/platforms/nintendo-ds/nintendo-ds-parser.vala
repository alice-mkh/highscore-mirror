// This file is part of Highscore. License: GPL-3.0+.

// Documentation: https://gbdev.io/pandocs/The_Cartridge_Header.html
public class Highscore.NintendoDs.Parser : GameParser {
    private const size_t GAME_CODE_OFFSET = 12;
    private const size_t GAME_CODE_LENGTH = 4;

    private string game_code;

    public Parser (Platform platform, File file) {
        base (platform, file);
    }

    public override bool parse () throws Error {
        var stream = new DataInputStream (file.read ());

        stream.seek (GAME_CODE_OFFSET, SET);
        var game_code_buffer = new uint8[GAME_CODE_LENGTH + 1];

        stream.read (game_code_buffer);
        game_code_buffer[GAME_CODE_LENGTH] = 0;

        game_code = ((string) game_code_buffer).dup ();

        return true;
    }

    public override GameMetadata? get_metadata () throws Error {
        return new Metadata (game_code);
    }
}
