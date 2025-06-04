// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameSettings : Object {
    public Game game { get; construct; }

    private SettingsBackend backend;

    private Settings settings;
    private Settings game_settings;

    public bool load_state_on_startup {
        get {
            if (load_state_on_startup_modified)
                return game_settings.get_boolean ("load-state-on-startup");

            return settings.get_boolean ("load-state-on-startup");
        }
        set {
            game_settings.set_boolean ("load-state-on-startup", value);
        }
    }

    public bool load_state_on_startup_modified { get; private set; }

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

    public bool is_lcd_filter {
        get {
            return handheld_video_filter == "lcd";
        }
    }

    public bool crop_overscan {
        get {
            if (crop_overscan_modified)
                return game_settings.get_boolean ("crop-overscan");

            return settings.get_boolean ("crop-overscan");
        }
        set {
            game_settings.set_boolean ("crop-overscan", value);
        }
    }

    public bool crop_overscan_modified { get; private set; }

    public DeinterlacingMode deinterlacing {
        get {
            var str = local_deinterlacing;
            if (str == "default")
                str = settings.get_string ("deinterlacing");

            var mode = DeinterlacingMode.from_string (str);
            if (mode == null)
                return BLEND;

            return (DeinterlacingMode) mode;
        }
    }

    public string local_deinterlacing {
        owned get {
            return game_settings.get_string ("deinterlacing");
        }
        set {
            game_settings.set_string ("deinterlacing", value);
        }
    }

    public bool color_correction {
        get {
            if (color_correction_modified)
                return game_settings.get_boolean ("color-correction");

            return settings.get_boolean ("color-correction");
        }
        set {
            game_settings.set_boolean ("color-correction", value);
        }
    }

    public bool color_correction_modified { get; private set; }

    public bool interframe_blending {
        get {
            if (interframe_blending_modified)
                return game_settings.get_boolean ("interframe-blending");

            return settings.get_boolean ("interframe-blending");
        }
        set {
            game_settings.set_boolean ("interframe-blending", value);
        }
    }

    public bool interframe_blending_modified { get; private set; }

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

        settings.changed["load-state-on-startup"].connect (update_load_state_on_startup);
        settings.changed["console-video-filter"].connect (update_console_video_filter);
        settings.changed["handheld-video-filter"].connect (update_handheld_video_filter);
        settings.changed["crop-overscan"].connect (update_crop_overscan);
        settings.changed["deinterlacing"].connect (update_deinterlacing);
        settings.changed["color-correction"].connect (update_color_correction);
        settings.changed["interframe-blending"].connect (update_interframe_blending);

        game_settings.changed["load-state-on-startup"].connect (update_load_state_on_startup);
        game_settings.changed["console-video-filter"].connect (update_console_video_filter);
        game_settings.changed["handheld-video-filter"].connect (update_handheld_video_filter);
        game_settings.changed["crop-overscan"].connect (update_crop_overscan);
        game_settings.changed["deinterlacing"].connect (update_deinterlacing);
        game_settings.changed["color-correction"].connect (update_color_correction);
        game_settings.changed["interframe-blending"].connect (update_interframe_blending);

        update_load_state_on_startup ();
        update_console_video_filter ();
        update_handheld_video_filter ();
        update_crop_overscan ();
        update_deinterlacing ();
        update_color_correction ();
        update_interframe_blending ();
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

    private void update_load_state_on_startup () {
        load_state_on_startup_modified = game_settings.get_user_value ("load-state-on-startup") != null;

        notify_property ("load-state-on-startup");
    }

    private void update_console_video_filter () {
        notify_property ("console-video-filter");
    }

    private void update_handheld_video_filter () {
        notify_property ("handheld-video-filter");
        notify_property ("is-lcd-filter");
    }

    private void update_crop_overscan () {
        crop_overscan_modified = game_settings.get_user_value ("crop-overscan") != null;

        notify_property ("crop-overscan");
    }

    private void update_deinterlacing () {
        notify_property ("deinterlacing");
    }

    private void update_color_correction () {
        color_correction_modified = game_settings.get_user_value ("color-correction") != null;

        notify_property ("color-correction");
    }

    private void update_interframe_blending () {
        interframe_blending_modified = game_settings.get_user_value ("interframe-blending") != null;

        notify_property ("interframe-blending");
    }

    public void reset_load_state_on_startup () {
        game_settings.reset ("load-state-on-startup");
    }

    public void reset_crop_overscan () {
        game_settings.reset ("crop-overscan");
    }

    public void reset_color_correction () {
        game_settings.reset ("color-correction");
    }

    public void reset_interframe_blending () {
        game_settings.reset ("interframe-blending");
    }
}
