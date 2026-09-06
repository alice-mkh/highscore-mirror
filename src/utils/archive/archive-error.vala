// This file is part of Highscore. License: GPL-3.0-or-later

internal errordomain Highscore.ArchiveError {
    OPEN_ARCHIVE_FAILED,
    CLOSE_ARCHIVE_FAILED,
    WRITE_HEADER_FAILED,
    DIDNT_REACH_EOF,
    READ_HEADER_FAILED,
    WRITE_BLOCK_FAILED,
}
