// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.DatabaseMigrations {
    // Add cover_path to the games table
    private void migrate_to_1 (Sqlite.Database database) throws DatabaseError {
        DatabaseUtils.exec (database,
            "ALTER TABLE games ADD cover_path TEXT NULL;",
        null);
    }

    // Split media table out of games
    private void migrate_to_2 (Sqlite.Database database) throws DatabaseError {
        DatabaseUtils.exec (database, Database.CREATE_MEDIA_TABLE_QUERY, null);

        DatabaseUtils.exec (database, """
            INSERT INTO media (game_uid, position, uid, path, extra_paths)
            SELECT uid, 0, uid, path, extra_paths FROM games;
        """, null);

        DatabaseUtils.exec (database,
            "ALTER TABLE games DROP COLUMN path;",
        null);

        DatabaseUtils.exec (database,
            "ALTER TABLE games DROP COLUMN extra_paths;",
        null);
    }

    // Add metadata_version column to the games table
    // Drop and re-add cover_path to maintain the correct ordering
    private void migrate_to_3 (Sqlite.Database database) throws DatabaseError {
        DatabaseUtils.exec (database,
            "ALTER TABLE games DROP COLUMN cover_path;",
        null);

        DatabaseUtils.exec (database, """
            ALTER TABLE games
            ADD COLUMN metadata_version INTEGER NOT NULL DEFAULT 0;
        """, null);

        DatabaseUtils.exec (database,
            "ALTER TABLE games ADD COLUMN cover_path TEXT NULL;",
        null);
    }

    internal void migrate (Sqlite.Database database, int version) throws DatabaseError {
        if (version == 1)
            migrate_to_1 (database);

        if (version == 2)
            migrate_to_2 (database);

        if (version == 3)
            migrate_to_3 (database);
    }
}
