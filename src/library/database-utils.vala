// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.DatabaseUtils {
    internal void begin_transaction (Sqlite.Database database) throws DatabaseError {
        exec (database, "BEGIN TRANSACTION;", null);
    }

    internal void commit (Sqlite.Database database) throws DatabaseError {
        exec (database, "COMMIT;", null);
    }

    internal void rollback (Sqlite.Database database) throws DatabaseError {
        exec (database, "ROLLBACK;", null);
    }

    internal void exec (Sqlite.Database database, string query, Sqlite.Callback? callback) throws DatabaseError {
        string error_message;

        if (unlikely (database.exec (query, callback, out error_message) != Sqlite.OK)) {
            throw new DatabaseError.EXECUTION_FAILED (
                "Execution failed: %s", error_message
            );
        }
    }

    internal static Sqlite.Statement prepare (Sqlite.Database database, string query) throws DatabaseError {
        Sqlite.Statement statement;
        if (unlikely (database.prepare_v2 (query, query.length, out statement) != Sqlite.OK)) {
            throw new DatabaseError.PREPARATION_FAILED (
                "Preparation failed: %s", database.errmsg ()
            );
        }

        return statement;
    }

    internal static void bind_text (Sqlite.Statement statement, string parameter, string? text) throws DatabaseError {
        var position = statement.bind_parameter_index (parameter);
        if (unlikely (position <= 0)) {
            throw new DatabaseError.BINDING_FAILED (
                "Couldn't bind text to the parameter “%s”, unexpected position: %d",
                parameter, position
            );
        }

        if (text != null)
            statement.bind_text (position, text);
        else
            statement.bind_null (position);
    }

    internal static void bind_int (Sqlite.Statement statement, string parameter, int value) throws DatabaseError {
        var position = statement.bind_parameter_index (parameter);
        if (unlikely (position <= 0)) {
            throw new DatabaseError.BINDING_FAILED (
                "Couldn't bind int to the parameter “%s”, unexpected position: %d",
                parameter, position
            );
        }

        statement.bind_int (position, value);
    }

    internal static void bind_int64 (Sqlite.Statement statement, string parameter, int64 value) throws DatabaseError {
        var position = statement.bind_parameter_index (parameter);
        if (unlikely (position <= 0)) {
            throw new DatabaseError.BINDING_FAILED (
                "Couldn't bind int64 to the parameter “%s”, unexpected position: %d",
                parameter, position
            );
        }

        statement.bind_int64 (position, value);
    }
}
