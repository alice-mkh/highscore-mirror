// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Library : Object {
    public delegate void ScanProgressCallback (uint n_games, double percentage);

    public signal void game_added ();
    public signal void game_renamed (Game game);
    public signal void game_removed ();

    public signal void recent_added ();
    public signal void recent_removed ();
    public signal void recent_changed ();

    public signal void game_starred ();
    public signal void game_unstarred ();

    public signal void deferred_error (string message, Error e);

    private static Library instance;

    private Database database;

    private ListStore games;
    private HashTable<string, Game> games_table;

    public enum DeferredAction {
        NONE,
        REMOVE_FROM_RECENT,
        MOVE_TO_TRASH,
        UNSTAR,
    }

    private Game[] deferred_games;

    public DeferredAction deferred_action {
        get; private set; default = NONE;
    }

    public int n_deferred_games {
        get { return deferred_games.length; }
    }

    public LibraryModel model { get; private set; }

    public static Library get_instance () {
        if (instance == null)
            instance = new Library ();

        return instance;
    }

    construct {
        var data_dir = Environment.get_user_data_dir ();
        var db_path = Path.build_filename (data_dir, "highscore", "library.sqlite3");

        try {
            database = new Database (db_path);
        } catch (DatabaseError e) {
            error ("Failed to create the database: %s", e.message);
        }

        model = new LibraryModel ();

        deferred_games = {};
    }

    public async void load_games () {
        var games = new ListStore (typeof (Game));
        var games_table = new HashTable<string, Game> (str_hash, str_equal);

        new Thread<void> ("library-load-thread", () => {
            Game[] rescan_games = {};

            try {
                database.load_games (game => {
                    if (game.needs_rescan) {
                        rescan_games += game;
                    } else {
                        games.append (game);
                        games_table[game.uid] = game;
                    }
                });
            } catch (DatabaseError e) {
                critical ("Failed to load games from the database: %s", e.message);
            }

            foreach (var game in rescan_games) {
                try {
                    var new_game = rescan_game (game);

                    // Most of the time the UID will be the same, so we just
                    // need to update the metadata and so on. If it's different,
                    // we have to treat it as removing the old game and adding
                    // a new one, atomically. We also migrate cover, settings
                    // and controls
                    if (new_game.uid != game.uid) {
                        database.update_game_with_uid (game, new_game);

                        var old_cover = LibraryUtils.get_cover_override (game);
                        var new_cover = LibraryUtils.get_cover_override (new_game);
                        if (old_cover.query_exists () && !new_cover.query_exists ()) {
                            old_cover.move (new_cover, NONE);
                            invalidate_cover_cache_sync (game);
                        }

                        var settings_dir = GameSettings.get_settings_dir ();
                        var old_settings = settings_dir.get_child (game.uid);
                        var new_settings = settings_dir.get_child (new_game.uid);
                        if (old_settings.query_exists () && !new_settings.query_exists ())
                            old_settings.move (new_settings, NONE);

                        var old_controls = ControlsConfig.get_user_dir_for_game (game);
                        var new_controls = ControlsConfig.get_user_dir_for_game (new_game);
                        if (old_controls.query_exists () && !new_controls.query_exists ())
                            old_controls.move (new_controls, NONE);
                    } else {
                        database.update_game (new_game);
                    }

                    games.append (new_game);
                    games_table[new_game.uid] = new_game;
                } catch (Error e) {
                    critical ("Failed to rescan game %s: %s", game.title, e.message);

                    try {
                        database.remove_game (game, false);
                    } catch (DatabaseError e) {
                        critical (
                            "Failed to remove game %s from the database: %s",
                            game.title, e.message
                        );
                    }
                }
            }

            load_games.callback ();
        });

        yield;

        model.set_games (games);
        this.games = games;
        this.games_table = games_table;
    }

    private Game rescan_game (Game game) throws Error {
        GameParser? first_parser = null;
        Media[] media = {};

        var registry = PlatformRegistry.get_instance ();

        foreach (var m in game.get_media ()) {
            var info = m.file.query_info (
                FileAttribute.STANDARD_CONTENT_TYPE,
                NOFOLLOW_SYMLINKS,
                null
            );
            var content_type = info.get_content_type ();
            var mime_type = ContentType.get_mime_type (content_type);

            var platforms = registry.list_platforms_for_mime_type (mime_type);
            bool parsed = false;

            foreach (var platform in platforms) {
                var parser = platform.create_parser (m.file);

                if (parser.parse ()) {
                    if (first_parser == null)
                        first_parser = parser;

                    media += parser.create_media ();
                    parsed = true;
                    break;
                }
            }

            if (!parsed) {
                throw new LibraryError.RESCAN_FAILED (
                    "Failed to rescan %s", game.title
                );
            }
        }

        var new_game = first_parser.create_game (media);

        new_game.populate_data_from_previous (game);

        return new_game;
    }

    public async void rescan (ScanProgressCallback? callback, Cancellable? cancellable = null) {
        var settings = new Settings ("app.drey.Highscore");
        var library_path = settings.get_string ("library-dir");
        var library_dir = File.new_for_path (library_path);

        var new_games = new ListStore (typeof (Game));
        var new_games_table = new HashTable<string, Game> (str_hash, str_equal);
        uint n_games = 0;
        uint n_files = 0;
        uint n_scanned = 0;

        new Thread<void> ("library-scan-thread", () => {
            var cache_dir = LibraryUtils.get_cover_cache_dir ();

            string[] sizes = {};

            if (cache_dir.query_exists ()) {
                try {
                    var enumerator = cache_dir.enumerate_children (
                        FileAttribute.STANDARD_NAME,
                        NONE,
                        cancellable
                    );

                    if (cancellable.is_cancelled ())
                        return;

                    for (var info = enumerator.next_file (); info != null; info = enumerator.next_file ())
                        sizes += info.get_name ();
                } catch (Error e) {
                    critical ("Failed to enumerate cache dirs: %s", e.message);
                }
            }

            var scanner = new GameScanner (library_dir, cancellable, game => {
                if (game.uid in new_games_table)
                    return;

                new_games.append (game);
                new_games_table[game.uid] = game;

                try {
                    if (has_game (game) || !database.add_game (game))
                        database.update_game (game);
                } catch (DatabaseError e) {
                    critical ("Failed to add or update game: %s", e.message);
                }

                try {
                    var old_game = find_game_by_uid (game.uid);
                    if (old_game != null)
                        game.populate_data_from_previous (old_game);

                    if (game.cover == null ||
                        old_game == null ||
                        old_game.cover == null ||
                        !game.cover.equal (old_game.cover)) {
                        invalidate_cache_for_sizes (game, sizes);
                    } else {
                        maybe_invalidate_cache (game, sizes);
                    }
                } catch (Error e) {
                    critical ("Failed to invalidate cover cache: %s", e.message);
                }
            }, (n_f, n_s, n_g) => {
                AtomicUint.set (ref n_games, n_g);
                AtomicUint.set (ref n_files, n_f);
                AtomicUint.set (ref n_scanned, n_s);

                if (callback != null) {
                    Idle.add_once (() => {
                        var n = AtomicUint.get (ref n_games);
                        var f = AtomicUint.get (ref n_files);
                        var s = AtomicUint.get (ref n_scanned);

                        callback (n, (double) s / (double) f);
                    });
                }
            });

            scanner.scan ();

            if (cancellable != null && cancellable.is_cancelled ()) {
                rescan.callback ();
                return;
            }

            new_games.sort ((CompareDataFunc<Object>) Game.compare_id);

            int i = 0, j = 0;

            if (games != null) {
                uint n = games.get_n_items ();
                while (i < n) {
                    var old_game = games.get_item (i) as Game;

                    if (j >= new_games.get_n_items ()) {
                        i++;
                        try {
                            database.remove_game (old_game, false);
                        } catch (DatabaseError e) {
                            critical ("Failed to remove game: %s", e.message);
                        }
                        continue;
                    }

                    var new_game = new_games.get_item (j) as Game;

                    if (old_game.uid == new_game.uid) {
                        i++;
                        j++;

                        if (old_game.title != old_game.default_title)
                            new_game.title = old_game.title;

                        continue;
                    }

                    if (strcmp (new_game.uid, old_game.uid) > 0) {
                        i++;
                        try {
                            database.remove_game (old_game, false);
                        } catch (DatabaseError e) {
                            critical ("Failed to remove game: %s", e.message);
                        }

                        try {
                            invalidate_cache_for_sizes (old_game, sizes);
                        } catch (Error e) {
                            critical ("Failed to remove cover: %s", e.message);
                        }
                        continue;
                    }

                    j++;
                }
            }

            rescan.callback ();
        });

        yield;

        if (cancellable != null && cancellable.is_cancelled ())
            return;

        callback (n_games, (double) n_scanned / (double) n_files);

        model.set_games (new_games);
        games = new_games;
        games_table = new_games_table;
    }

    private void maybe_invalidate_cache (Game game, string[] sizes) throws Error {
        if (game.cover == null)
            return;

        var cover_info = game.cover.query_info (FileAttribute.TIME_CHANGED, NONE);
        uint64 cover_time = cover_info.get_attribute_uint64 (FileAttribute.TIME_CHANGED);

        var cache_dir = LibraryUtils.get_cover_cache_dir ();

        foreach (var size in sizes) {
            var size_dir = cache_dir.get_child (size);
            var image = size_dir.get_child (@"$(game.uid).png");

            if (!image.query_exists ())
                continue;

            var image_info = image.query_info (FileAttribute.TIME_CREATED, NONE);
            uint64 image_time = image_info.get_attribute_uint64 (FileAttribute.TIME_CREATED);

            if (cover_time > image_time)
                image.delete ();
        }
    }

    private void invalidate_cache_for_sizes (Game game, string[] sizes) throws Error {
        var cache_dir = LibraryUtils.get_cover_cache_dir ();

        foreach (var size in sizes) {
            var size_dir = cache_dir.get_child (size);
            var image = size_dir.get_child (@"$(game.uid).png");

            if (!image.query_exists ())
                continue;

            image.delete ();
        }
    }

    public async void invalidate_cover_cache (Game game) throws Error {
        var cache_dir = LibraryUtils.get_cover_cache_dir ();
        if (!cache_dir.query_exists ())
            return;

        var enumerator = yield cache_dir.enumerate_children_async (
            FileAttribute.STANDARD_NAME, NONE
        );

        for (var info = enumerator.next_file (); info != null; info = enumerator.next_file ()) {
            var name = info.get_name ();
            var size_dir = cache_dir.get_child (name);
            var image = size_dir.get_child (@"$(game.uid).png");

            if (!image.query_exists ())
                continue;

            yield image.delete_async ();
        }

        game.cover_changed ();
    }

    public void invalidate_cover_cache_sync (Game game) throws Error {
        var cache_dir = LibraryUtils.get_cover_cache_dir ();
        if (!cache_dir.query_exists ())
            return;

        var enumerator = cache_dir.enumerate_children (
            FileAttribute.STANDARD_NAME, NONE
        );

        for (var info = enumerator.next_file (); info != null; info = enumerator.next_file ()) {
            var name = info.get_name ();
            var size_dir = cache_dir.get_child (name);
            var image = size_dir.get_child (@"$(game.uid).png");

            if (!image.query_exists ())
                continue;

            image.delete ();
        }

        game.cover_changed ();
    }

    public async void override_cover (Game game, File file) throws Error {
        var override_file = LibraryUtils.get_cover_override (game);

        var parent = override_file.get_parent ();
        if (!parent.query_exists ())
            parent.make_directory_with_parents ();

        yield file.copy_async (override_file, OVERWRITE | TARGET_DEFAULT_PERMS);
        yield invalidate_cover_cache (game);
    }

    public async void override_cover_with_texture (Game game, Gdk.Texture texture) throws Error {
        var override_file = LibraryUtils.get_cover_override (game);

        var parent = override_file.get_parent ();
        if (!parent.query_exists ())
            parent.make_directory_with_parents ();

        uint8[] data = new uint8[texture.width * texture.height * 4];
        texture.download (data, texture.width * 4);

        var bytes = new Bytes.take (data);

        var creator = new Gly.Creator ("image/png");
        creator.add_frame (
            texture.width, texture.height, B8G8R8A8_PREMULTIPLIED, bytes
        );

        var image = creator.create ();
        bytes = image.get_data ();

        yield override_file.replace_contents_async (
            bytes.get_data (), null, false, REPLACE_DESTINATION, null, null
        );

        yield invalidate_cover_cache (game);
    }

    public async void remove_cover_override (Game game) throws Error {
        var override_file = LibraryUtils.get_cover_override (game);

        yield override_file.delete_async ();
        yield invalidate_cover_cache (game);
    }

    public bool has_cover_override (Game game) {
        var override_file = LibraryUtils.get_cover_override (game);

        return override_file.query_exists ();
    }

    public bool has_game (Game game) {
        if (games_table == null)
            return false;

        return game.uid in games_table;
    }

    public Game? find_game_by_uid (string uid) {
        if (games_table == null)
            return null;

        return games_table[uid];
    }

    public async void import_game (Game game) throws Error {
        var settings = new Settings ("app.drey.Highscore");
        var library_path = settings.get_string ("library-dir");

        var library_dir = File.new_for_path (library_path);

        bool needs_copy = false;

        Media[] imported_media = {};

        foreach (var media in game.get_media ()) {
            if (!media.file.has_prefix (library_dir)) {
                needs_copy = true;
                break;
            }

            if (!needs_copy && media.extra_paths != null) {
                foreach (var extra_path in media.extra_paths) {
                    var extra_file = File.new_for_path (extra_path);

                    if (!extra_file.has_prefix (library_dir)) {
                        needs_copy = true;
                        break;
                    }
                }
            }

            if (needs_copy)
                break;
        }

        File dest_dir = null;

        if (needs_copy) {
            var imports_dir = FileUtils.get_directory_safely (library_dir, "Imports", true);
            var platform_dir = FileUtils.get_directory_safely (
                imports_dir, game.platform.name, true
            );

            var media = game.get_media ();

            if (media.length > 1 || media[0].extra_paths != null || game.cover != null) {
                var name = LibraryUtils.get_common_name (media) ?? game.title;

                dest_dir = FileUtils.get_directory_safely (platform_dir, name, false);
            } else {
                dest_dir = platform_dir;
            }

            if (!dest_dir.query_exists ())
                dest_dir.make_directory_with_parents ();
        }

        foreach (var media in game.get_media ()) {
            if (!needs_copy) {
                imported_media += new Media (media.uid, media.file, media.extra_paths);
                continue;
            }

            string[]? extra_paths = null;

            var rom_name = media.file.get_basename ();
            var dest = FileUtils.get_file_with_unique_name (dest_dir, rom_name);

            yield media.file.copy_async (dest, TARGET_DEFAULT_PERMS);

            if (media.extra_paths != null) {
                extra_paths = {};

                foreach (var extra_path in media.extra_paths) {
                    var extra_file = File.new_for_path (extra_path);
                    var extra_dest = dest_dir.get_child (extra_file.get_basename ());

                    yield extra_file.copy_async (extra_dest, TARGET_DEFAULT_PERMS);

                    extra_paths += extra_dest.get_path ();
                }
            }

            imported_media += new Media (media.uid, dest, extra_paths);
        }

        File? imported_cover = null;

        if (needs_copy && game.cover != null) {
            var info = game.cover.query_info (
                FileAttribute.STANDARD_CONTENT_TYPE,
                NONE
            );

            var content_type = info.get_content_type ();
            var mime_type = ContentType.get_mime_type (content_type);
            var cover_extension = ImageUtils.get_extension_for_mime_type (mime_type) ?? "cover";

            var dest = FileUtils.replace_extension (
                imported_media[0].file, cover_extension
            );

            yield game.cover.copy_async (dest, TARGET_DEFAULT_PERMS);

            imported_cover = dest;
        } else {
            imported_cover = game.cover;
        }

        var imported_game = new Game (
            imported_media,
            game.platform,
            game.uid,
            game.title,
            game.default_title,
            game.metadata,
            game.last_played,
            game.starred,
            game.played_time
        );

        imported_game.cover = imported_cover;

        database.add_game (imported_game);

        uint pos = games.insert_sorted (
            imported_game, (CompareDataFunc<Object>) Game.compare_id
        );
        games_table[imported_game.uid] = imported_game;

        model.items_changed (pos, 0, 1);

        recent_added ();
    }

    public void rename_game (Game game, string? title) throws Error {
        if (title == null)
            title = game.default_title;

        if (title == game.default_title)
            database.reset_game_title (game);
        else
            database.rename_game (game, title);

        game.title = title;

        game_renamed (game);
    }

    public async void star_game (Game game) throws Error {
        if (deferred_action == UNSTAR)
            yield commit ();

        game.starred = true;
        database.star_game (game);

        game_starred ();
    }

    public async void unstar_game (Game game) throws Error {
        if (deferred_action == UNSTAR)
            yield commit ();

        game.starred = false;
        database.unstar_game (game);

        game_unstarred ();
    }

    public async void unstar_game_deferred (Game game) {
        if (deferred_action != UNSTAR) {
            if (deferred_action != NONE)
                yield commit ();

            deferred_action = UNSTAR;
        }

        game.starred = false;
        game.deferred_action = deferred_action;
        deferred_games += game;

        game_unstarred ();
    }

    public string? find_title (Game game) throws Error {
        return database.find_game_title (game);
    }

    public Game? find_game_by_media (Media media) throws Error {
        var game_uid = database.find_game_uid_from_media (media);

        if (game_uid == null)
            return null;

        return find_game_by_uid (game_uid);
    }

    public void update_last_played (Game game) throws Error {
        bool newly_added = game.last_played == null;

        game.last_played = new DateTime.now_utc ();

        if (game.deferred_action == REMOVE_FROM_RECENT) {
            game.deferred_action = NONE;
            recent_added ();
        }

        database.update_last_played (game);

        if (newly_added)
            recent_added ();
        else
            recent_changed ();
    }

    public void update_played_time (Game game) throws Error {
        database.update_played_time (game);
    }

    public async void remove_from_recent (Game game) {
        if (deferred_action != REMOVE_FROM_RECENT) {
            if (deferred_action != NONE)
                yield commit ();

            deferred_action = REMOVE_FROM_RECENT;
        }

        game.deferred_action = deferred_action;
        deferred_games += game;

        recent_removed ();
    }

    public async bool can_trash (Game game) throws Error {
        var files = game.get_all_files ();

        foreach (var file in files) {
            var info = yield file.query_info_async (
                FileAttribute.ACCESS_CAN_TRASH,
                NONE
            );

            if (!info.get_attribute_boolean (FileAttribute.ACCESS_CAN_TRASH))
                return false;
        }

        return true;
    }

    public async void move_to_trash (Game game) {
        if (deferred_action != MOVE_TO_TRASH) {
            if (deferred_action != NONE)
                yield commit ();

            deferred_action = MOVE_TO_TRASH;
        }

        game.deferred_action = deferred_action;
        deferred_games += game;

        game_removed ();
    }

    public void undo () {
        foreach (var game in deferred_games)
            game.deferred_action = NONE;

        if (deferred_action == REMOVE_FROM_RECENT)
            recent_added ();

        if (deferred_action == MOVE_TO_TRASH)
            game_added ();

        if (deferred_action == UNSTAR) {
            foreach (var game in deferred_games)
                game.starred = true;

            game_starred ();
        }

        deferred_games = {};
        deferred_action = NONE;
    }

    public async void commit () {
        if (deferred_action == NONE)
            return;

        var deferred_games = this.deferred_games;
        this.deferred_games = {};

        var action = deferred_action;
        deferred_action = NONE;

        if (action == REMOVE_FROM_RECENT) {
            foreach (var game in deferred_games) {
                try {
                    if (game.deferred_action == REMOVE_FROM_RECENT)
                        database.remove_from_recent (game);
                } catch (Error e) {
                    critical ("Failed to remove from recent: %s", e.message);
                }

                game.last_played = null;
                game.deferred_action = NONE;
            }
        }

        if (action == MOVE_TO_TRASH) {
            foreach (var game in deferred_games) {
                try {
                    yield trash_game (game);
                } catch (Error error) {
                    deferred_error (
                        _("Failed to move '%s' to trash: %s").printf (
                            Markup.escape_text (game.title), error.message
                        ),
                        error
                    );
                }
            }
        }

        if (action == UNSTAR) {
            foreach (var game in deferred_games) {
                try {
                    database.unstar_game (game);
                } catch (Error error) {
                    deferred_error (
                        _("Failed to unstar '%s': %s").printf (
                            Markup.escape_text (game.title), error.message
                        ),
                        error
                    );
                }
            }
        }
    }

    private async void trash_game (Game game) throws Error {
        uint position;

        var settings = new Settings ("app.drey.Highscore");
        var library_path = settings.get_string ("library-dir");
        var library_dir = File.new_for_path (library_path);

        assert (games.find_with_equal_func (game, (EqualFunc<Game>) Game.equal, out position));
        games.remove (position);

        games_table.remove (game.uid);
        database.remove_game (game, true);

        var files = game.get_all_files ();
        var parent = yield FileUtils.find_common_parent (files, library_dir);

        if (parent != null) {
            yield parent.trash_async ();
        } else {
            foreach (var file in files)
                yield file.trash_async ();
        }

        model.items_changed (position, 1, 0);
    }

    public async void delete_game (Game game) throws Error {
        uint position;

        assert (games.find_with_equal_func (game, (EqualFunc<Game>) Game.equal, out position));
        games.remove (position);

        games_table.remove (game.uid);
        database.remove_game (game, true);

        var files = game.get_all_files ();
        foreach (var file in files)
            yield file.delete_async ();

        model.items_changed (position, 1, 0);
    }
}

private errordomain Highscore.LibraryError {
    RESCAN_FAILED
}
