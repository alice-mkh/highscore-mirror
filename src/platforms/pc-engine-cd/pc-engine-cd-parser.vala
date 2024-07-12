// This file is part of Highscore. License: GPL-3.0+.

public errordomain Highscore.PcEngineCd.ParserError {
    MISSING_BIN,
}

public class Highscore.PcEngineCd.Parser : GameParser {
    private const string CD_MAGIC_VALUE = "PC Engine CD-ROM SYSTEM";

    private string[] data_paths;

    public Parser (Platform platform, File file) {
        base (platform, file);
    }

    public override bool parse () throws Error {
        var context = Object.new (typeof (Mirage.Context)) as Mirage.Context;
        var disc = context.load_image ({ file.get_path () });

        if (disc.get_number_of_tracks () < 2)
            return false;

        var track = disc.get_track_by_index (1);
        if (track.get_sector_type () != MODE1)
            return false;

        data_paths = CdUtils.get_bin_filenames (disc);

        return CdUtils.find_magic_string (track, CD_MAGIC_VALUE);
    }

    public override string[]? get_extra_paths () {
        return data_paths;
    }
}
