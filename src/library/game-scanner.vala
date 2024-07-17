// This file is part of Highscore. License: GPL-3.0+.

public class Highscore.GameScanner : Object {
    public delegate void GameCallback (Game game, uint n_files, uint n_scanned);

    private delegate void ScanFunc (File file, FileInfo info);

    private File library_dir;
    private unowned GameCallback callback;

    private Cancellable cancellable;

    private uint n_files;
    private uint n_scanned;

    private HashTable<string, GameParser> media_set_parsers;

    public GameScanner (File library_dir, GameCallback callback) {
        this.library_dir = library_dir;
        this.callback = callback;
    }

    public void scan () {
        cancellable = new Cancellable ();
        n_files = 0;
        n_scanned = 0;
        media_set_parsers = new HashTable<string, GameParser> (str_hash, str_equal);

        scan_directory (library_dir, count_file);
        scan_directory (library_dir, scan_file);

        combine_media_sets ();
    }

    public void stop () {
        cancellable.cancel ();
    }

    private void scan_directory (File directory, ScanFunc func) {
        FileEnumerator enumerator;

        try {
            enumerator = directory.enumerate_children (
                FileAttribute.STANDARD_NAME + "," +
                FileAttribute.STANDARD_TYPE + "," +
                FileAttribute.STANDARD_CONTENT_TYPE,
                NOFOLLOW_SYMLINKS,
                cancellable
            );
        } catch (Error e) {
            critical (
                "Failed to index directory %s: %s",
                directory.get_path (), e.message
            );
            return;
        }

        FileInfo info = null;

        while (true) {
            try {
                info = enumerator.next_file (cancellable);
            } catch (Error e) {
                critical (
                    "Failed to enumerate file: %s", e.message
                );
            }

            if (info == null || cancellable.is_cancelled ())
                break;

            var name = info.get_name ();
            var file_type = info.get_file_type ();

            if (file_type == DIRECTORY)
                scan_directory (directory.get_child (name), func);
            else
                func (directory.get_child (name), info);
        }
    }

    private void count_file (File file, FileInfo info) {
        n_files++;
    }

    private void scan_file (File file, FileInfo info) {
        var content_type = info.get_content_type ();
        var mime_type = ContentType.get_mime_type (content_type);

        var register = PlatformRegister.get_register ();
        var platforms = register.list_platforms_for_mime_type (mime_type);
        Game? game = null;

        foreach (var platform in platforms) {
            try {
                var parser = GameParser.create (platform, file);

                if (parser.parse ()) {
                    if (parser.get_incomplete ()) {
                        if (parser.current_media in media_set_parsers)
                            return;

                        media_set_parsers[parser.current_media] = parser;
                        return;
                    }

                    var media = parser.create_media ();

                    game = parser.create_game ({ media });
                    break;
                }
            } catch (Error e) {
                critical (
                    "Failed to parse the game %s: %s\n",
                    file.get_path (), e.message
                );
                continue;
            }
        }

        add_game (game);
    }

    private void add_game (Game? game) {
        n_scanned++;

        if (game == null)
            return;

        game.cover = LibraryUtils.find_cover (game, cancellable);

        callback (game, n_files, n_scanned);
    }

    private void combine_media_sets () {
        media_set_parsers.foreach_steal ((media_id, parser) => {
            var media_set = parser.get_media_set ();

            Media[] media = {};

            foreach (var id in media_set) {
                if (!(id in media_set_parsers))
                    return true;

                try {
                    media += media_set_parsers[id].create_media ();
                } catch (Error e) {
                    critical ("Failed to create media: %s", e.message);
                }
            }

            try {
                var game = parser.create_game (media);

                add_game (game);
            } catch (Error e) {
                critical ("Failed to create game: %s", e.message);
            }

            return true;
        });
    }
}
