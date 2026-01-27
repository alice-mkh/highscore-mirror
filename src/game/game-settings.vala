// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GameSettings : Object {
    [Signal (detailed=true)]
    public signal void changed (string key);

    [Signal (detailed=true)]
    public signal void filter_changed (string filter);

    public Game game { get; construct; }

    private SettingsBackend backend;

    private Settings settings;
    private Settings game_settings;
    private HashTable<Hs.Platform, Settings> platform_settings;
    private HashTable<Hs.Platform, Settings> platform_game_settings;
    private HashTable<string, Settings> filter_settings;
    private HashTable<string, Settings> filter_game_settings;

    private enum SettingType {
        BOOLEAN,
        ENUM,
        DOUBLE
    }

    private struct SettingData {
        SettingType type;
    }

    private HashTable<string, SettingData?> settings_data;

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

    private bool tv_defaults {
        get { return game_settings.get_boolean ("tv-defaults"); }
    }

    public TVSignal tv_signal {
        get {
            if (local_console_video_filter != "" && !tv_defaults)
                return (TVSignal) game_settings.get_enum ("tv-signal");

            return (TVSignal) settings.get_enum ("tv-signal");
        }
    }

    public double tv_brightness {
        get {
            if (local_console_video_filter != "" && !tv_defaults)
                return game_settings.get_double ("tv-brightness");

            return settings.get_double ("tv-brightness");
        }
    }

    public double tv_contrast {
        get {
            if (local_console_video_filter != "" && !tv_defaults)
                return game_settings.get_double ("tv-contrast");

            return settings.get_double ("tv-contrast");
        }
    }

    public double tv_sharpness {
        get {
            if (local_console_video_filter != "" && !tv_defaults)
                return game_settings.get_double ("tv-sharpness");

            return settings.get_double ("tv-sharpness");
        }
    }

    public double tv_saturation {
        get {
            if (local_console_video_filter != "" && !tv_defaults)
                return game_settings.get_double ("tv-saturation");

            return settings.get_double ("tv-saturation");
        }
    }

    public double tv_tint {
        get {
            if (local_console_video_filter != "" && !tv_defaults)
                return game_settings.get_double ("tv-tint");

            return settings.get_double ("tv-tint");
        }
    }

    public bool lcd_defaults {
        get { return game_settings.get_boolean ("lcd-defaults"); }
    }

    public bool lcd_blur {
        get {
            if (local_handheld_video_filter != "" && !lcd_defaults)
                return game_settings.get_boolean ("lcd-blur");

            return settings.get_boolean ("lcd-blur");
        }
    }

    public GameSettings (Game game) {
        Object (game: game);
    }

    construct {
        var settings_dir = get_settings_dir ();

        platform_settings = new HashTable<Hs.Platform, Settings> (direct_hash, direct_equal);
        platform_game_settings = new HashTable<Hs.Platform, Settings> (direct_hash, direct_equal);

        filter_settings = new HashTable<string, Settings> (str_hash, str_equal);
        filter_game_settings = new HashTable<string, Settings> (str_hash, str_equal);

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

        settings_data = new HashTable<string, SettingData?> (str_hash, str_equal);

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

        register_enum_setting ("tv-signal");
        register_double_setting ("tv-brightness");
        register_double_setting ("tv-contrast");
        register_double_setting ("tv-sharpness");
        register_double_setting ("tv-saturation");
        register_double_setting ("tv-tint");

        register_boolean_setting ("lcd-blur");

        setup_tv ();
        setup_lcd ();

        notify["console-video-filter"].connect (update_tv);
        notify["handheld-video-filter"].connect (update_lcd);

        var color_correction_prefs = game.platform.get_all_color_correction_preferences ();

        var register = PlatformRegister.get_instance ();

        foreach (var pref in color_correction_prefs) {
            var platform = register.get_platform (pref.platform);

            if (!(pref.platform in platform_settings)) {
                platform_settings[pref.platform] = platform.get_settings ();
                platform_game_settings[pref.platform] = get_platform (pref.platform);
            }

            register_platform_enum_setting (pref.platform, pref.key);
        }
    }

    private string get_prefixed_key (string key, Hs.Platform? platform) {
        if (platform == null)
            return key;

        var platform_id = PlatformRegister.get_instance ().get_platform (platform).id;
        return @"$platform_id:$key";
    }

    private void register_boolean_setting (string key) {
        assert (!(key in settings_data));

        settings_data[key] = { BOOLEAN };

        settings.changed[key].connect (update_setting);
        game_settings.changed[key].connect (update_setting);

        update_setting (key);
    }

    private void register_enum_setting (string key) {
        assert (!(key in settings_data));

        settings_data[key] = { ENUM };

        settings.changed[key].connect (update_setting);
        game_settings.changed[key].connect (update_setting);

        update_setting (key);
    }

    private void register_double_setting (string key) {
        assert (!(key in settings_data));

        settings_data[key] = { DOUBLE };

        settings.changed[key].connect (update_setting);
        game_settings.changed[key].connect (update_setting);

        update_setting (key);
    }

    private void register_platform_enum_setting (Hs.Platform platform, string key) {
        var prefixed_key = get_prefixed_key (key, platform);
        assert (!(prefixed_key in settings_data));

        settings_data[prefixed_key] = { ENUM };

        platform_settings[platform].changed[key].connect (() => {
            update_platform_setting (platform, key);
        });
        platform_game_settings[platform].changed[key].connect (() => {
            update_platform_setting (platform, key);
        });

        update_platform_setting (platform, key);
    }

    private void setup_tv () {
        game_settings.changed["tv-defaults"].connect (update_tv);
        update_tv ();
    }

    private void update_tv () {
        update_setting ("tv-signal");
        update_setting ("tv-brightness");
        update_setting ("tv-contrast");
        update_setting ("tv-sharpness");
        update_setting ("tv-saturation");
        update_setting ("tv-tint");
    }

    private void setup_lcd () {
        game_settings.changed["lcd-defaults"].connect (update_lcd);
        update_lcd ();
    }

    private void update_lcd () {
        update_setting ("lcd-blur");
    }

    private void update_setting (string key) {
        changed[key] (key);
        notify_property (key);
    }

    private void update_platform_setting (Hs.Platform platform, string key) {
        var prefixed_key = get_prefixed_key (key, platform);

        changed[prefixed_key] (prefixed_key);
    }

    public static File get_settings_dir () {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "settings");

        return File.new_for_path (save_dir_path);
    }

    public Settings? get_platform (Hs.Platform platform) {
        var id = PlatformRegister.get_instance ().get_platform (platform).id;
        var schema = @"app.drey.Highscore.game.platforms.$id";

        return new Settings.with_backend (schema, backend);
    }

    private void update_console_video_filter () {
        notify_property ("console-video-filter");
    }

    private void update_handheld_video_filter () {
        notify_property ("handheld-video-filter");
    }

    private inline Settings get_settings (string key, Hs.Platform? platform) {
        if (platform != null)
            return platform_settings[platform];

        return settings;
    }

    private inline Settings get_game_settings_for_key (string key, Hs.Platform? platform) {
        if (platform != null)
            return platform_game_settings[platform];

        return game_settings;
    }

    private inline SettingType? get_setting_type (string key, Hs.Platform? platform) {
        var prefixed_key = get_prefixed_key (key, platform);

        if (prefixed_key in settings_data)
            return settings_data[prefixed_key].type;

        return null;
    }

    public bool get_boolean (string key, Hs.Platform? platform = null) {
        return_val_if_fail (get_setting_type (key, platform) == BOOLEAN, false);

        if (get_modified (key, platform))
            return get_game_settings_for_key (key, platform).get_boolean (key);

        return get_settings (key, platform).get_boolean (key);
    }

    public void set_boolean (string key, bool value, Hs.Platform? platform = null) {
        return_if_fail (get_setting_type (key, platform) == BOOLEAN);

        get_game_settings_for_key (key, platform).set_boolean (key, value);
    }

    public double get_double (string key, Hs.Platform? platform = null) {
        return_val_if_fail (get_setting_type (key, platform) == DOUBLE, 0.0);

        if (get_modified (key, platform))
            return get_game_settings_for_key (key, platform).get_double (key);

        return get_settings (key, platform).get_double (key);
    }

    public void set_double (string key, double value, Hs.Platform? platform = null) {
        return_if_fail (get_setting_type (key, platform) == DOUBLE);

        get_game_settings_for_key (key, platform).set_double (key, value);
    }

    public int? get_enum_local (string key, Hs.Platform? platform = null) {
        return_val_if_fail (get_setting_type (key, platform) == ENUM, null);

        if (get_modified (key, platform))
            return get_game_settings_for_key (key, platform).get_enum (key);

        return null;
    }

    public int get_enum (string key, Hs.Platform? platform = null) {
        return_val_if_fail (get_setting_type (key, platform) == ENUM, 0);

        var local = get_enum_local (key, platform);

        if (local == null)
            return get_settings (key, platform).get_enum (key);
        else
            return local;
    }

    public void set_enum (string key, int value, Hs.Platform? platform = null) {
        return_if_fail (get_setting_type (key, platform) == ENUM);

        get_game_settings_for_key (key, platform).set_enum (key, value);
    }

    public bool get_modified (string key, Hs.Platform? platform = null) {
        return get_game_settings_for_key (key, platform).get_user_value (key) != null;
    }

    public void reset (string key, Hs.Platform? platform = null) {
        get_game_settings_for_key (key, platform).reset (key);
    }

    public Variant get_filter_settings_values (string filter) {
        ensure_filter (filter);

        if (!filter_game_settings[filter].get_boolean ("defaults"))
            return filter_game_settings[filter].get_value ("settings");

        return filter_settings[filter].get_value ("settings");
    }

    private void ensure_filter (string filter) {
        if (!(filter in filter_settings)) {
            var settings = new Settings.with_path (
                "app.drey.Highscore.video-filter",
                @"/app/drey/Highscore/video-filter/$filter/"
            );

            settings.changed["settings"].connect (() => {
                notify_filter_changed (filter);
            });

            filter_settings[filter] = settings;

            notify_filter_changed (filter);
        }

        if (!(filter in filter_game_settings)) {
            var settings = new Settings.with_backend_and_path (
                "app.drey.Highscore.game.video-filter",
                backend,
                @"/app/drey/Highscore/game/video-filter/$filter/"
            );

            settings.changed["settings"].connect (() => {
                notify_filter_changed (filter);
            });

            settings.changed["defaults"].connect (() => {
                notify_filter_changed (filter);
            });

            filter_game_settings[filter] = settings;

            notify_filter_changed (filter);
        }
    }

    private void notify_filter_changed (string filter) {
        filter_changed[filter] (filter);
    }

    public Settings get_game_settings () {
        return game_settings;
    }

    public Settings get_filter_settings (string filter) {
        ensure_filter (filter);

        return filter_game_settings[filter];
    }
}
