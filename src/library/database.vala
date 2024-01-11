// This file is part of Highscore. License: GPL-3.0+.

private class Highscore.Database : Object {
    public delegate void GameLoadedCallback (Game game);

    private Sqlite.Database database;

    private const string CREATE_GAMES_TABLE_QUERY = """
        CREATE TABLE IF NOT EXISTS games (
            id INTEGER PRIMARY KEY NOT NULL,
            uid TEXT NOT NULL UNIQUE,
            title TEXT NOT NULL,
            platform TEXT NOT NULL,
            path TEXT NOT NULL,
            metadata TEXT NULL
        );
    """;

    private const string CREATE_UID_INDEX_QUERY = """
        CREATE UNIQUE INDEX IF NOT EXISTS idx_games_uid ON games (uid);
    """;

    private const string CREATE_TITLE_INDEX_QUERY = """
        CREATE INDEX IF NOT EXISTS idx_games_title ON games (title, platform, uid);
    """;

    private const string ADD_GAME_QUERY = """
        INSERT INTO games (
            uid, title, platform, path, metadata
        ) VALUES (
            $UID, $TITLE, $PLATFORM, $PATH, $METADATA
        );
    """;

    private const string UPDATE_GAME_QUERY = """
        UPDATE games SET
            title = $TITLE,
            platform = $PLATFORM,
            path = $PATH,
            metadata = $METADATA
        WHERE uid = $UID;
    """;

    private const string REMOVE_GAME_QUERY = """
        DELETE FROM games WHERE uid = $UID;
    """;

    private const string LIST_GAMES_QUERY = """
        SELECT uid, title, platform, path, metadata
        FROM games
        ORDER BY uid;
    """;

    private Sqlite.Statement add_game_query;
    private Sqlite.Statement update_game_query;
    private Sqlite.Statement remove_game_query;
    private Sqlite.Statement list_games_query;

    public Database (string path) throws DatabaseError {
        if (Sqlite.Database.open (path, out database) != Sqlite.OK)
            throw new DatabaseError.COULDNT_OPEN ("Couldn’t open the database for “%s”.", path);

        DatabaseUtils.exec (database, CREATE_GAMES_TABLE_QUERY, null);
        DatabaseUtils.exec (database, CREATE_UID_INDEX_QUERY, null);
        DatabaseUtils.exec (database, CREATE_TITLE_INDEX_QUERY, null);

        add_game_query = DatabaseUtils.prepare (database, ADD_GAME_QUERY);
        update_game_query = DatabaseUtils.prepare (database, UPDATE_GAME_QUERY);
        remove_game_query = DatabaseUtils.prepare (database, REMOVE_GAME_QUERY);
        list_games_query = DatabaseUtils.prepare (database, LIST_GAMES_QUERY);
    }

    public bool add_game (Game game) throws DatabaseError {
        var uid = game.uid;
        var title = game.title;
        var platform = game.platform.id;
        var path = game.file.get_path ();
        string? metadata;

        if (game.metadata != null) {
            var variant = game.metadata.serialize ();

            if (variant != null)
                metadata = variant.print (false);
            else
                metadata = null;
        } else {
            metadata = null;
        }

        add_game_query.reset ();
        DatabaseUtils.bind_text (add_game_query, "$UID", uid);
        DatabaseUtils.bind_text (add_game_query, "$TITLE", title);
        DatabaseUtils.bind_text (add_game_query, "$PLATFORM", platform);
        DatabaseUtils.bind_text (add_game_query, "$PATH", path);
        DatabaseUtils.bind_text (add_game_query, "$METADATA", metadata);

        var result = add_game_query.step ();

        if (result == Sqlite.CONSTRAINT)
            return false;

        if (result != Sqlite.DONE) {
            throw new DatabaseError.EXECUTION_FAILED (
                "Couldn't add game (%s, %s, %s, %s, %s)",
                uid, title, platform, path, metadata
            );
        }

        return true;
    }

    public void update_game (Game game) throws DatabaseError {
        var uid = game.uid;
        var title = game.title;
        var platform = game.platform.id;
        var path = game.file.get_path ();
        string? metadata;

        if (game.metadata != null) {
            var variant = game.metadata.serialize ();

            if (variant != null)
                metadata = variant.print (false);
            else
                metadata = null;
        } else {
            metadata = null;
        }

        update_game_query.reset ();
        DatabaseUtils.bind_text (update_game_query, "$UID", uid);
        DatabaseUtils.bind_text (update_game_query, "$TITLE", title);
        DatabaseUtils.bind_text (update_game_query, "$PLATFORM", platform);
        DatabaseUtils.bind_text (update_game_query, "$PATH", path);
        DatabaseUtils.bind_text (update_game_query, "$METADATA", metadata);

        if (update_game_query.step () != Sqlite.DONE) {
            throw new DatabaseError.EXECUTION_FAILED (
                "Couldn't update game (%s, %s, %s, %s, %s)",
                uid, title, platform, path, metadata
            );
        }
    }

    public void remove_game (Game game) throws DatabaseError {
        remove_game_by_uid (game.uid);
    }

    public void load_games (
        GameLoadedCallback game_callback
    ) throws DatabaseError {
        list_games_query.reset ();

        string[] invalid_games = {};

        while (list_games_query.step () == Sqlite.ROW) {
            var uid = list_games_query.column_text (0);
            var title = list_games_query.column_text (1);
            var platform_id = list_games_query.column_text (2);
            var path = list_games_query.column_text (3);
            var metadata = list_games_query.column_text (4);

            try {
                var game = create_game (
                    uid, title, platform_id, path, metadata
                );

                game_callback (game);
            } catch (DatabaseError.INVALID_GAME error) {
                debug ("Couldn't load game %s: %s", title, error.message);
                invalid_games += uid;
            }
        }

        foreach (var uid in invalid_games)
            remove_game_by_uid (uid);
    }

    private void remove_game_by_uid (string uid) throws DatabaseError {
        remove_game_query.reset ();

        print ("Removing game: %s\n", uid);

        DatabaseUtils.bind_text (remove_game_query, "$UID", uid);

        var result = remove_game_query.step ();
        if (result == Sqlite.ROW)
            return;

        if (result != Sqlite.DONE)
            throw new DatabaseError.EXECUTION_FAILED ("Failed to delete game '%s'", uid);
    }

    private Game create_game (
        string uid,
        string title,
        string platform_id,
        string path,
        string? metadata_str
    ) throws DatabaseError {
        var platform = PlatformRegister.get_register ().get_platform (platform_id);
        if (platform == null)
            throw new DatabaseError.INVALID_GAME ("Unknown platform: %s", platform_id);

        var file = File.new_for_path (path);
        if (!file.query_exists ())
            throw new DatabaseError.INVALID_GAME ("File doesn't exist %s", path);

        var metadata = GameMetadata.create (platform);
        if (metadata != null) {
            Variant variant;

            try {
                var type = metadata.serialize_type ();
                variant = Variant.parse (type, metadata_str);
            } catch (VariantParseError e) {
                throw new DatabaseError.INVALID_GAME (
                    "Failed to parse metadata '%s': %s", metadata_str, e.message
                );
            }

            metadata.deserialize (variant);
        }

        return new Game (file, platform, uid, title, metadata);
    }
}
