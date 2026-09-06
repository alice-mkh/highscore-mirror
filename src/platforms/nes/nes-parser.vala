// This file is part of Highscore. License: GPL-3.0-or-later

// Reference: https://www.nesdev.org/wiki/INES
// Reference: https://www.nesdev.org/wiki/NES_2.0
internal class Highscore.Nes.Parser : GameParser {
    private const string MAGIC_NUMBER = "NES\x1a";

    private const size_t HEADER_SIZE = 0x10;
    private const size_t TRAINER_SIZE = 0x200;

    private System system;
    private Accessory accessory;

    public Parser (Highscore.Platform platform, File file) {
        base (platform, file);
    }

    private bool parse_header (
        uint8[] header,
        out size_t prg_size,
        out size_t chr_size,
        out bool has_trainer,
        out uint8 expansion,
        out uint8 cpu_timing
    ) {
        // Check magic number
        for (int i = 0; i < MAGIC_NUMBER.length; i++) {
            if (header[i] != ((uint8[]) MAGIC_NUMBER)[i]) {
                parser_debug ("No header found");
                prg_size = chr_size = 0;
                has_trainer = false;
                expansion = 0;
                cpu_timing = 0xFF;
                return false;
            }
        }

        has_trainer = (header[6] & 0x04) > 0;

        // Check header type
        uint8 byte_7 = header[7];

        // NES 2.0
        if ((byte_7 & 0x0C) == 0x08) {
            uint8 prg_lsb = header[4];
            uint8 prg_msb = header[9] & 0xF;

            uint8 chr_lsb = header[5];
            uint8 chr_msb = (header[9] & 0xF0) >> 4;

            if (prg_msb == 0xF) {
                // Exponent-multiplier notation
                uint8 multiplier = prg_lsb & 0x03;
                uint8 exponent = (prg_lsb >> 2) & 0x3F;

                prg_size = (2 << (exponent - 1)) * (multiplier * 2 + 1);
            } else {
                // Simple notation
                prg_size = (prg_msb << 8 | prg_lsb) * 0x4000;
            }

            if (chr_msb == 0xF) {
                // Exponent-multiplier notation
                uint8 multiplier = chr_lsb & 0x03;
                uint8 exponent = (chr_lsb >> 2) & 0x3F;

                chr_size = (2 << (exponent - 1)) * (multiplier * 2 + 1);
            } else {
                // Simple notation
                chr_size = (chr_msb << 8 | chr_lsb) * 0x2000;
            }

            cpu_timing = header[12];
            expansion = header[15];

            parser_debug (
                "Found NES 2.0 header, PRG size: 0x%lx, CHR size: 0x%lx, trainer: %s",
                prg_size, chr_size, has_trainer ? "yes" : "no"
            );

            return true;
        }

        // iNES
        prg_size = header[4] * 0x4000;
        chr_size = header[5] * 0x2000;
        expansion = 0;
        cpu_timing = 0xFF;

        parser_debug (
            "Found iNES header, PRG size: 0x%lx, CHR size: 0x%lx, trainer: %s",
            prg_size, chr_size, has_trainer ? "yes" : "no"
        );

        return true;
    }

    public override bool parse () throws Error {
        var stream = file.read ();

        var info = file.query_info (FileAttribute.STANDARD_SIZE, NONE);
        int64 size = info.get_size ();

        if (size < HEADER_SIZE) {
            parser_debug ("File is too small, discarding");
            return false;
        }

        var header = new uint8[HEADER_SIZE];
        stream.read (header);

        size_t prg_size, chr_size;
        bool has_trainer;
        uint8 expansion, cpu_timing;

        bool has_header = parse_header (
            header,
            out prg_size,
            out chr_size,
            out has_trainer,
            out expansion,
            out cpu_timing
        );

        size_t trainer_size = has_trainer ? TRAINER_SIZE : 0;

        if (has_header && HEADER_SIZE + trainer_size + prg_size + chr_size > size) {
            parser_debug (
                "File is too small, expected at least 0x%x bytes",
                HEADER_SIZE + trainer_size + prg_size + chr_size
            );
            return false;
        }

        if (cpu_timing != 0xFF) {
            cpu_timing &= 0x03;

            if (cpu_timing == 0)
                system = FAMICOM | NES_NTSC;

            if (cpu_timing == 1)
                system = NES_PAL;

            if (cpu_timing == 2)
                system = ANY;

            if (cpu_timing == 3)
                system = DENDY;

            parser_debug (
                "Found CPU timing in the header: 0x%x (%s)",
                cpu_timing, system.to_string ()
            );

        }

        if (expansion != 0) {
            accessory = Accessory.from_expansion_device (expansion);

            parser_debug (
                "Found expansion device in the header: 0x%x (%s)",
                expansion, accessory.to_string ()
            );

            return true;
        }

        Bytes bytes;

        if (has_header) {
            if (trainer_size > 0)
                stream.seek (trainer_size, CUR);

            bytes = stream.read_bytes (prg_size + chr_size);
        } else {
            stream.seek (0, SET);
            bytes = stream.read_bytes ((size_t) size);
        }

        string sha1 = Checksum.compute_for_bytes (SHA1, bytes);

        parser_debug ("SHA-1: %s", sha1);

        var game_data = find_game_data (sha1);

        parser_debug (
            "Found game data in the database: %s, %s",
            game_data.system.to_string (),
            game_data.accessory.to_string ()
        );

        system = game_data.system;
        accessory = game_data.accessory;

        return true;
    }

    public override GameMetadata? get_metadata () throws Error {
        return new Metadata (system, accessory);
    }
}
