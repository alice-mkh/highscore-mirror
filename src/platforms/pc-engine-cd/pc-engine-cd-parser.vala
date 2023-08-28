// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.PcEngineCdParser : GameParser {
    private const string CUE_MIME_TYPE = "application/x-cue";
    private const string CD_MAGIC_VALUE = "PC Engine CD-ROM SYSTEM";

    public PcEngineCdParser (Platform platform, File file) {
        base (platform, file);
    }

    public override void parse () throws Error {
        if (!is_valid_disc ())
            throw new GameParserError.NOT_A_GAME ("“%s” isn’t a valid TurboGrafx-CD disc.", file.get_path ());
    }

    private bool is_valid_disc () throws Error {
        var file_info = file.query_info (FileAttribute.STANDARD_CONTENT_TYPE, FileQueryInfoFlags.NONE);
        var mime_type = file_info.get_content_type ();

        File bin_file;
        switch (mime_type) {
        case CUE_MIME_TYPE:
            var cue = new CueSheet (file);
            if (cue.tracks_number < 2)
                return false;

            var track = cue.get_track (1);
            if (!track.track_mode.is_mode1 ())
                return false;

            bin_file = track.file.file;

            break;
        // TODO Add support for binary files.
        default:
            return false;
        }

        var path = bin_file.get_path ();
        var offsets = Grep.get_offsets (path, CD_MAGIC_VALUE);

        return offsets.length > 0;
    }
}
