// This file is part of Highscore. License: GPL-3.0+.

public abstract class Highscore.PlatformFilter : Object {
    public signal void changed ();

    public Game game { get; construct; }
    public Runner? runner { get; construct; }
    public Snapshot? snapshot { get; construct; }

    public abstract string get_path ();

    public abstract void setup (GLShader shader, int screen_id);

    private static PlatformFilter? create (
        Game game,
        Runner? runner,
        Snapshot? snapshot
    ) {
        var type = game.platform.filter_type;

        if (type == Type.NONE && game.platform.parent != null)
            type = game.platform.parent.filter_type;

        if (type == Type.NONE)
            return null;

        return Object.new (
            type, game: game, runner: runner, snapshot: snapshot
        ) as PlatformFilter;
    }

    public static PlatformFilter? create_from_runner (Runner runner) {
        return create (runner.game, runner, null);
    }

    public static PlatformFilter? create_from_snapshot (Snapshot snapshot) {
        return create (snapshot.game, null, snapshot);
    }
}
