// This file is part of Highscore. License: GPL-3.0+.

// Documentation: https://gbdev.io/pandocs/The_Cartridge_Header.html
public class Highscore.GameBoyParser : GameParser {
    private const size_t TITLE_OFFSET = 0x134;
    private const size_t TITLE_LENGTH = 0x10;

    private const uint8 GBC_SUPPORTED = 0x80;
    private const uint8 GBC_REQUIRED = 0xC0;

    private const size_t NEW_LICENSEE_LENGTH = 2;
    private const string NEW_LICENSEE_NINTENDO = "01";

    private const uint8 SGB_SUPPORTED = 0x03;

    // Relative offset after reading the SGB features byte
    private const size_t OLD_LICENSEE_OFFSET = 4;
    private const uint8 OLD_LICENSEE_POST_SGB = 0x33;
    private const uint8 OLD_LICENSEE_NINTENDO = 0x01;

    private GameBoyHeader header;

    public GameBoyParser (Platform platform, File file) {
        base (platform, file);
    }

    public override void parse () throws Error {
        var stream = new DataInputStream (file.read ());

        stream.seek (TITLE_OFFSET, SET);

        var title_buffer = new uint8[TITLE_LENGTH];
        stream.read (title_buffer);

        uint8 gbc_features = title_buffer[0xF];

        if (gbc_features == GBC_SUPPORTED || gbc_features == GBC_REQUIRED)
            title_buffer[0xF] = 0;

        print ((string) title_buffer);

        var new_licensee = new uint8[NEW_LICENSEE_LENGTH];
        stream.read (new_licensee);

        uint8 sgb_features = stream.read_byte ();

        stream.seek (OLD_LICENSEE_OFFSET, CUR);
        uint8 old_licensee = stream.read_byte ();

        bool new_licensee_is_nintendo = Posix.strncmp (
            NEW_LICENSEE_NINTENDO,
            (string) new_licensee,
            NEW_LICENSEE_LENGTH
        ) == 0;

        header = {
            game_boy_title: (string) title_buffer,
            supports_sgb: sgb_features == SGB_SUPPORTED &&
                          old_licensee == OLD_LICENSEE_POST_SGB,
            supports_gbc: gbc_features == GBC_SUPPORTED ||
                          gbc_features == GBC_REQUIRED,
            requires_gbc: gbc_features == GBC_REQUIRED,
            is_nintendo: old_licensee == OLD_LICENSEE_NINTENDO ||
                         new_licensee_is_nintendo
        };
    }

    public override Game create_game () throws Error {
        var uid = get_uid ();
        var title = get_title ();

        var game = new GameBoyGame (
            file,
            platform,
            uid,
            title,
            header
        );

        return game;
    }
}
