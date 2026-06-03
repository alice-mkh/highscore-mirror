// This file is part of Highscore. License: GPL-3.0-or-later

// Reference: https://retrocomputing.stackexchange.com/questions/27518/did-the-pc-engine-turbografx-super-cd-rom-have-a-standardized-file-system
// https://docs.retroachievements.org/developer-docs/game-identification.html#nec
public class Highscore.PcEngineCd.Parser : GameParser {
    private const string MAGIC_STRING = "PC Engine CD-ROM SYSTEM";
    private const int MAGIC_OFFSET = 32;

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

        if (disc.get_number_of_tracks () < 2) {
            parser_debug ("Game must have at least 2 tracks, discarding");
            return false;
        }

        var track = disc.get_track_by_index (1);
        if (track.get_sector_type () != MODE1) {
            parser_debug ("Track 2 is not Mode 1, discarding");
            return false;
        }

        // Get the first sector
        int start = track.get_track_start ();
        var sector = track.get_sector (start + 1, false);
        if (sector == null)
            throw new ParserError.IO_ERROR ("Failed to get sector 1");

        unowned uint8[] data;
        if (!sector.get_data (out data))
            throw new ParserError.IO_ERROR ("Failed to read sector data");

        for (int i = 0; i < MAGIC_STRING.length; i++) {
            if (data[MAGIC_OFFSET + i] != ((uint8[]) MAGIC_STRING)[i]) {
                parser_debug ("Didn't find magic string, discarding");
                return false;
            }
        }

        data_paths = CdUtils.get_disc_extra_paths (file.get_path (), disc);
        checksum = CdUtils.get_disc_checksum (disc);

        parser_debug ("Success");
        return true;
    }

    public override string get_media_uid () throws Error {
        return @"$(platform.id)-$checksum";
    }

    public override string[]? get_extra_paths () {
        return data_paths;
    }
}
