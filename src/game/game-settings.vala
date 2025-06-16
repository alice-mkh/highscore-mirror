// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameSettings : Object {
    public signal void changed (string key);

    public Game game { get; construct; }

    private SettingsBackend backend;

    private Settings settings;
    private Settings game_settings;

    private GenericSet<string> boolean_settings;
    private GenericSet<string> enum_settings;

    public bool load_state_on_startup {
        get { return get_boolean ("load-state-on-startup"); }
    }

    public string console_video_filter {
        owned get {
            var local = local_console_video_filter;
            if (local != "")
                return local;

            return settings.get_string ("console-video-filter");
        }
    }

    public string local_console_video_filter {
        owned get {
            return game_settings.get_string ("console-video-filter");
        }
        set {
            game_settings.set_string ("console-video-filter", value);
        }
    }

    public string handheld_video_filter {
        owned get {
            var local = local_handheld_video_filter;
            if (local != "")
                return local;

            return settings.get_string ("handheld-video-filter");
        }
    }

    public string local_handheld_video_filter {
        owned get {
            return game_settings.get_string ("handheld-video-filter");
        }
        set {
            game_settings.set_string ("handheld-video-filter", value);
        }
    }

    public bool crop_overscan {
        get { return get_boolean ("crop-overscan"); }
    }

    public DeinterlacingMode deinterlacing {
        get { return (DeinterlacingMode) get_enum ("deinterlacing"); }
    }

    public bool color_correction {
        get { return get_boolean ("color-correction"); }
    }

    public bool interframe_blending {
        get { return get_boolean ("interframe-blending"); }
    }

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

        boolean_settings = new GenericSet<string> (str_hash, str_equal);
        enum_settings = new GenericSet<string> (str_hash, str_equal);

        register_boolean_setting ("load-state-on-startup");

        settings.changed["console-video-filter"].connect (update_console_video_filter);
        game_settings.changed["console-video-filter"].connect (update_console_video_filter);
        update_console_video_filter ();

        register_enum_setting ("deinterlacing");
        register_boolean_setting ("crop-overscan");

        game_settings.changed["handheld-video-filter"].connect (update_handheld_video_filter);
        settings.changed["handheld-video-filter"].connect (update_handheld_video_filter);
        update_handheld_video_filter ();

        register_boolean_setting ("color-correction");
        register_boolean_setting ("interframe-blending");
    }

    private void register_boolean_setting (string key) {
        assert (!(key in boolean_settings));

        boolean_settings.add (key);

        settings.changed[key].connect (update_setting);
        game_settings.changed[key].connect (update_setting);

        update_setting (key);
    }

    private void register_enum_setting (string key) {
        assert (!(key in enum_settings));

        enum_settings.add (key);

        settings.changed["deinterlacing"].connect (update_setting);
        game_settings.changed["deinterlacing"].connect (update_setting);

        update_setting (key);
    }

    private void update_setting (string key) {
        changed (key);
        notify_property (key);
    }

    private File get_settings_dir () {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "settings");

        return File.new_for_path (save_dir_path);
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

    private void update_console_video_filter () {
        notify_property ("console-video-filter");
    }

    private void update_handheld_video_filter () {
        notify_property ("handheld-video-filter");
    }

    public bool get_boolean (string key) requires (key in boolean_settings) {
        if (get_modified (key))
            return game_settings.get_boolean (key);

        return settings.get_boolean (key);
    }

    public void set_boolean (string key, bool value) requires (key in boolean_settings) {
        game_settings.set_boolean (key, value);
    }

    public int? get_enum_local (string key) requires (key in enum_settings) {
        if (get_modified (key))
            return game_settings.get_enum (key);

        return null;
    }

    public int get_enum (string key) requires (key in enum_settings) {
        var mode = get_enum_local (key);

        if (mode == null)
            return settings.get_enum (key);
        else
            return mode;
    }

    public void set_enum (string key, int value) requires (key in enum_settings) {
        game_settings.set_enum (key, value);
    }

    public bool get_modified (string key) {
        return game_settings.get_user_value (key) != null;
    }

    public void reset (string key) {
        game_settings.reset (key);
    }
}
