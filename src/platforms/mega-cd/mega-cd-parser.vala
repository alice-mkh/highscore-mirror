// This file is part of Highscore. License: GPL-3.0-or-later

// Reference: https://en.wikibooks.org/wiki/Genesis_Programming
internal class Highscore.MegaCd.Parser : GameParser {
    private const size_t OFFSET = 0x100;

    private const size_t SERIAL_OFFSET = 0x180;
    private const size_t SERIAL_LENGTH = 14;

    private const size_t DEVICE_OFFSET = 0x190;
    private const size_t DEVICE_LENGTH = 16;

    private string serial;
    private string devices;

    private string[] data_paths;
    private string checksum;

    public Parser (Highscore.Platform platform, File file) {
        base (platform, file);
    }

    public override bool parse () throws Error {
        var context = Object.new (typeof (Mirage.Context)) as Mirage.Context;
        var disc = context.load_image ({ file.get_path () });

        if (disc.get_medium_type () != CD) {
            parser_debug ("Not a CD, discarding");
            return false;
        }

        if (disc.get_number_of_tracks () < 1) {
            parser_debug ("Game must have at least 1 track, discarding");
            return false;
        }

        var track = disc.get_track_by_index (0);
        if (track.get_sector_type () != MODE1) {
            parser_debug ("Track 1 is not Mode 1, discarding");
            return false;
        }

        var parser = new ISO9660.Parser (track);
        uint8[] system_area = parser.get_system_area ();

        var hw_id = ISO9660.sanitize_string ((char[]) &system_area[0], 16);
        if (hw_id != "SEGADISCSYSTEM") {
            parser_debug ("Wrong hardware ID, discarding");
            return false;
        }

        var system_str = ISO9660.sanitize_string ((char[]) &system_area[OFFSET], 15);
        if (system_str != "SEGA MEGA DRIVE" &&
            system_str != "SEGA GENESIS" &&
            system_str != " SEGA MEGA DRIV" &&
            system_str != "SEGA_SEGA_CD" &&
            system_str != "SEGA are Regist" &&
            system_str != "SEGA 32X") {
            parser_debug ("Wrong magic string, discarding");
            return false;
        }

        bool requires_32x = system_str == "SEGA 32X";

        if (requires_32x && platform.platform != MEGA_CD_32X) {
            parser_debug ("32X game, discarding");
            return false;
        }

        if (!requires_32x && platform.platform == MEGA_CD_32X) {
            parser_debug ("Non-32X game, discarding");
            return false;
        }

        serial = ISO9660.sanitize_string (
            (char[]) &system_area[SERIAL_OFFSET], (int) SERIAL_LENGTH
        );

        var device_builder = new StringBuilder ();

        for (int i = 0; i < DEVICE_LENGTH; i++) {
            uint8 c = system_area[DEVICE_OFFSET + i];

            if (c == ' ' || c == 0 || c == 0xFF)
                continue;

            device_builder.append_c ((char) c);
        }

        devices = device_builder.free_and_steal ();

        data_paths = CdUtils.get_disc_extra_paths (file.get_path (), disc);
        checksum = CdUtils.get_disc_checksum (disc);

        parser_debug (
            "Found metadata: serial '%s', devices '%s'",
            serial, devices
        );

        return true;
    }

    public override string get_game_uid (Media[] media) throws Error {
        var prefix = @"$(platform.id)-";
        var builder = new StringBuilder ();

        foreach (var m in media) {
            var checksum = m.uid.replace (prefix, "");

            builder.append (checksum);
        }

        var checksum = Checksum.compute_for_string (
            MD5, builder.free_and_steal ()
        );

        return @"$prefix$checksum";
    }

    public override string get_media_uid () throws Error {
        return @"$(platform.id)-$checksum";
    }

    public override string[]? get_extra_paths () {
        return data_paths;
    }

    public override GameMetadata? get_metadata () throws Error {
        return new MegaDrive.Metadata (serial, devices);
    }
}
