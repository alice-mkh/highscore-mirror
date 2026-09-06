// This file is part of Highscore. License: GPL-3.0-or-later

// Documentation: https://ws.nesdev.org/wiki/ROM_header
internal class Highscore.WonderSwan.Parser : GameParser {
    private const size_t HEADER_LENGTH = 0x10;
    // Not really a magic number, but every WS ROM has this, might as well
    private const uint8 MAGIC_NUMBER = 0xEA;
    private const size_t FLAGS_OFFSET = 0xC;

    private bool vertical;

    public Parser (Highscore.Platform platform, File file) {
        base (platform, file);
    }

    public override bool parse () throws Error {
        var stream = new DataInputStream (file.read ());

        var info = file.query_info (
            FileAttribute.STANDARD_SIZE + "," +
            FileAttribute.STANDARD_CONTENT_TYPE,
            NONE
        );
        int64 size = info.get_size ();

        if (unlikely (size < HEADER_LENGTH)) {
            parser_debug ("File is too short, discarding");
            return false;
        }

        stream.seek (size - HEADER_LENGTH, SET);

        uint8 magic = stream.read_byte ();
        if (unlikely (magic != MAGIC_NUMBER)) {
            parser_debug ("Magic file mismatch, discarding");
            return false;
        }

        stream.seek (FLAGS_OFFSET - 1, CUR);

        uint8 flags = stream.read_byte ();

        vertical = (flags & 1) > 0;

        parser_debug (
            "Found metadata: %s",
            vertical ? "portrait" : "landscape"
        );

        return true;
    }

    public override GameMetadata? get_metadata () throws Error {
        return new Metadata (vertical);
    }
}
