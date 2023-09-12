// This file is part of Highscore. License: GPL-3.0+.

// Documentation: https://gbdev.io/pandocs/The_Cartridge_Header.html
public class Highscore.NintendoDsParser : GameParser {
    private const size_t GAME_CODE_OFFSET = 12;
    private const size_t GAME_CODE_LENGTH = 4;

    private NintendoDsHeader header;

    public NintendoDsParser (Platform platform, File file) {
        base (platform, file);
    }

    public override bool parse () throws Error {
        var stream = new DataInputStream (file.read ());

        stream.seek (GAME_CODE_OFFSET, SET);
        var game_code_buffer = new uint8[GAME_CODE_LENGTH];

        stream.read (game_code_buffer);

        header = {
            game_code: (string) game_code_buffer,
        };

        return true;
    }

    public override Game create_game () throws Error {
        var uid = get_uid ();
        var title = get_title ();

        var game = new NintendoDsGame (
            file,
            platform,
            uid,
            title,
            header
        );

        return game;
    }
}
