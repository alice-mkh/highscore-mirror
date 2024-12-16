// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameSettings : Object {
    public Game game { get; construct; }

    private SettingsBackend backend;

    private Settings settings;
    private Settings game_settings;

    public string video_filter { get; private set; }
    public bool interframe_blending { get; private set; }

    public GameSettings (Game game) {
        Object (game: game);
    }

    construct {
        var settings_dir = get_settings_dir ();

        try {
            if (!settings_dir.query_exists ())
                settings_dir.make_directory_with_parents ();
        } catch (Error e) {
            error ("Failed to initialize settings dir: %s", e.message);
        }

        var settings_file = settings_dir.get_child (game.uid);

        backend = SettingsBackend.keyfile_settings_backend_new (
            settings_file.peek_path (),
            "/app/drey/Highscore/game/",
            "common"
        );

        settings = new Settings ("app.drey.Highscore");

        game_settings = new Settings.with_backend (
            "app.drey.Highscore.game", backend
        );

        settings.changed["video-filter"].connect (update_video_filter);

        game_settings.changed["video-filter"].connect (update_video_filter);
        game_settings.changed["interframe-blending"].connect (update_interframe_blending);

        update_video_filter ();
        update_interframe_blending ();
    }

    private File get_settings_dir () {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "settings");

        return File.new_for_path (save_dir_path);
    }

    public Settings get_common () {
        return game_settings;
    }

    public Settings? get_platform () {
        var platform = game.platform;

        if (platform.parent != null)
            platform = platform.parent;

        var id = platform.id;
        var schema = @"app.drey.Highscore.game.platforms.$id";

        return new Settings.with_backend (schema, backend);
    }

    public Settings? get_addon_platform () {
        if (game.platform.parent == null)
            return null;

        var id = game.platform.id;
        var schema = @"app.drey.Highscore.game.platforms.$id";

        return new Settings.with_backend (schema, backend);
    }

    private void update_video_filter () {
        var local = game_settings.get_string ("video-filter");

        if (local == "")
            video_filter = settings.get_string ("video-filter");
        else
            video_filter = local;
    }

    private void update_interframe_blending () {
        interframe_blending = game_settings.get_boolean ("interframe-blending");
    }
}
