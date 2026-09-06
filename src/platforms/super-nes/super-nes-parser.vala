// This file is part of Highscore. License: GPL-3.0-or-later

// Reference: https://snes.nesdev.org/wiki/ROM_header

// score_header(), get_header_offset() and get_title() were adapted from bsnes-JG
// Copyright (C) 2004-2020 byuu
// Copyright (C) 2020-2022 Rupert Carmichael
// License: GPL-3.0-or-later
// Sources:
// - https://gitlab.com/jgemu/bsnes/-/blob/c7e1139df816e72cb15621917cebdedee21edb03/src/heuristics.cpp#L982-1040
// - https://gitlab.com/jgemu/bsnes/-/blob/c7e1139df816e72cb15621917cebdedee21edb03/src/heuristics.cpp#L466-478
// - https://gitlab.com/jgemu/bsnes/-/blob/c7e1139df816e72cb15621917cebdedee21edb03/src/heuristics.cpp#L778-881
internal class Highscore.SuperNes.Parser : GameParser {
    private const uint LOROM_OFFSET = 0x7FB0;
    private const uint HIROM_OFFSET = 0xFFB0;
    private const uint EXLOROM_OFFSET = 0x407FB0;
    private const uint EXHIROM_OFFSET = 0x40FFB0;

    private string title;
    private string fingerprint;

    public Parser (Highscore.Platform platform, File file) {
        base (platform, file);
    }

    private uint score_header (uint8[] data, uint address) {
        int score = 0;
        if (data.length < address + 0x50)
            return score;

        uint8  map_mode     = data[address + 0x25] & ~0x10; // Ignore FastROM bit
        uint16 complement   = data[address + 0x2C] << 0 | data[address + 0x2D] << 8;
        uint16 checksum     = data[address + 0x2E] << 0 | data[address + 0x2F] << 8;
        uint16 reset_vector = data[address + 0x4C] << 0 | data[address + 0x4D] << 8;

        // $00:0000-7fff is never ROM data
        if (reset_vector < 0x8000)
            return (int) score;

        // First instruction executed
        uint8 opcode = data[(address & ~0x7FFF) | (reset_vector & 0x7FFF)];

        // Most likely opcodes
        if (opcode == 0x78 || // sei
            opcode == 0x18 || // clc (clc; xce)
            opcode == 0x38 || // sec (sec; xce)
            opcode == 0x9C || // stz $nnnn (stz $4200)
            opcode == 0x4C || // jmp $nnnn
            opcode == 0x5C) { // jml $nnnnnn
            score += 8;
        }

        // Plausible opcodes
        if (opcode == 0xC2 || // rep #$nn
            opcode == 0xE2 || // sep #$nn
            opcode == 0xAD || // lda $nnnn
            opcode == 0xAE || // ldx $nnnn
            opcode == 0xAC || // ldy $nnnn
            opcode == 0xAF || // lda $nnnnnn
            opcode == 0xA9 || // lda #$nn
            opcode == 0xA2 || // ldx #$nn
            opcode == 0xA0 || // ldy #$nn
            opcode == 0x20 || // jsr $nnnn
            opcode == 0x22) { // jsl $nnnnnn
            score += 4;
        }

        // Implausible opcodes
        if (opcode == 0x40 || //rti
            opcode == 0x60 || // rts
            opcode == 0x6B || // rtl
            opcode == 0xCD || // cmp $nnnn
            opcode == 0xEC || // cpx $nnnn
            opcode == 0xCC) { // cpy $nnnn
            score -= 4;
        }

        // Least likely opcodes
        if (opcode == 0x00 || // brk #$nn
            opcode == 0x02 || // cop #$nn
            opcode == 0xDB || // stp
            opcode == 0x42 || // wdm
            opcode == 0xFF) { // sbc $nnnnnn,x
            score -= 8;
        }

        if (checksum + complement == 0xFFFF)
            score += 4;

        if (address == LOROM_OFFSET && map_mode == 0x20)
            score += 2;

        if (address == HIROM_OFFSET && map_mode == 0x21)
            score += 2;

        return (uint) int.max (0, score);
    }

    private uint get_header_offset (uint8[] data) {
        if (data.length < 0x8000)
            return 0;

        uint lorom = score_header (data, LOROM_OFFSET);
        uint hirom = score_header (data, HIROM_OFFSET);
        uint exlorom = score_header (data, EXLOROM_OFFSET);
        uint exhirom = score_header (data, EXHIROM_OFFSET);

        if (exlorom > 0)
            exlorom += 4;
        if (exhirom > 0)
            exhirom += 4;

        if (lorom >= hirom && lorom >= exlorom && lorom >= exhirom)
            return LOROM_OFFSET;

        if (hirom >= exlorom && hirom >= exhirom)
            return HIROM_OFFSET;

        if (exlorom >= exhirom)
            return EXLOROM_OFFSET;

        return EXHIROM_OFFSET;
    }

    private string? get_internal_title () throws Error {
        uint8[] data;
        file.load_contents (null, out data, null);

        uint offset = get_header_offset (data);

        // No header
        if (unlikely (offset == 0))
            return null;

        var builder = new StringBuilder ();

        for (uint n = 0; n < 0x15; n++) {
            uint c = data[offset + 0x10 + n];

            if (c == 0x00 || c == 0xff) {
                // Null terminator (padding)
            } else if (c >= 0x20 && c <= 0x7E) {
                // ASCII
                builder.append_c ((char) c);
            } else if (c >= 0xA1 && c <= 0xDF) {
                // JIS X 0201 (halfwidth katakana)
                builder.append_c ((char) c);
            } else {
                // Unknown
                builder.append_c ('?');
            }
        }

        var str = builder.free_and_steal ();

        try {
            str = GLib.convert (str, str.length, "UTF-8", "SHIFT_JIS");
        } catch (Error e) {
            warning ("Invalid title: %s", e.message);
        }

        return str.strip ();
    }

    public override bool parse () throws Error {
        title = get_internal_title ();
        fingerprint = Fingerprint.get_uid (file, platform.id);

        if (title != null)
            parser_debug ("Found title in the header: '%s'", title);
        else
            parser_debug ("Missing header");

        var md5 = fingerprint.replace ("snes-", "");
        var title_override = Databases.get_title_override (md5);

        if (title_override != null) {
            title = title_override;
            parser_debug ("Found title override: '%s'", title);
        }

        if (unlikely (title == "Super GAMEBOY" || title == "Super GAMEBOY2")) {
            parser_debug (
                "Skipping SGB%s firmware",
                title.has_suffix ("2") ? "2" : ""
            );

            return false;
        }

        return true;
    }

    public override string get_media_uid () throws Error {
        return fingerprint;
    }

    public override GameMetadata? get_metadata () throws Error {
        return new Metadata (title);
    }
}
