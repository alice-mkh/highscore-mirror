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

    private HashTable<Settings, Hs.Platform> settings_to_platform;
    private HashTable<Settings, string> settings_to_filter;

    private enum SettingType {
        BOOLEAN,
        ENUM,
        DOUBLE,
        STRING
    }

    private struct SettingData {
        SettingType type;
    }

    private HashTable<string, SettingData?> settings_data;

    public double audio_volume {
        get { return get_double ("audio-volume"); }
    }

    public bool audio_mute {
        get { return get_boolean ("audio-mute"); }
    }

    public bool load_state_on_startup {
        get { return get_boolean ("load-state-on-startup"); }
    }

    public string console_video_filter {
        owned get { return get_string ("console-video-filter"); }
    }

    public string handheld_video_filter {
        owned get { return get_string ("handheld-video-filter"); }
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
        get { return (TVSignal) get_tv_enum ("tv-signal"); }
    }

    public bool tv_comb_filter {
        get { return get_tv_boolean ("tv-comb-filter"); }
    }

    public double tv_brightness {
        get { return get_tv_double ("tv-brightness"); }
    }

    public double tv_contrast {
        get { return get_tv_double ("tv-contrast"); }
    }

    public double tv_sharpness {
        get { return get_tv_double ("tv-sharpness"); }
    }

    public double tv_saturation {
        get { return get_tv_double ("tv-saturation"); }
    }

    public double tv_tint {
        get { return get_tv_double ("tv-tint"); }
    }

    public double tv_noise {
        get { return get_tv_double ("tv-noise"); }
    }

    public CRTMask crt_mask {
        get { return (CRTMask) get_tv_enum ("crt-mask"); }
    }

    public double crt_line_weight {
        get { return get_tv_double ("crt-line-weight"); }
    }

    public double crt_blending {
        get { return get_tv_double ("crt-blending"); }
    }

    public double fast_forward_speed {
        get { return get_tv_double ("fast-forward-speed"); }
    }

    public double slow_motion_speed {
        get { return get_tv_double ("slow-motion-speed"); }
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

        settings_to_platform = new HashTable<Settings, Hs.Platform> (direct_hash, direct_equal);
        settings_to_filter = new HashTable<Settings, string> (direct_hash, direct_equal);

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

        register_double_setting ("audio-volume");
        register_boolean_setting ("audio-mute");

        register_boolean_setting ("load-state-on-startup");

        register_string_setting ("console-video-filter");
        register_enum_setting ("deinterlacing");
        register_boolean_setting ("crop-overscan");

        register_string_setting ("handheld-video-filter");
        register_boolean_setting ("color-correction");
        register_boolean_setting ("interframe-blending");

        register_enum_setting ("tv-signal");
        register_boolean_setting ("tv-comb-filter");
        register_double_setting ("tv-brightness");
        register_double_setting ("tv-contrast");
        register_double_setting ("tv-sharpness");
        register_double_setting ("tv-saturation");
        register_double_setting ("tv-tint");
        register_double_setting ("tv-noise");

        register_enum_setting ("crt-mask");
        register_double_setting ("crt-line-weight");
        register_double_setting ("crt-blending");

        register_double_setting ("fast-forward-speed");
        register_double_setting ("slow-motion-speed");

        setup_tv ();

        var color_correction_prefs = game.platform.get_all_color_correction_preferences ();

        var registry = PlatformRegistry.get_instance ();

        foreach (var pref in color_correction_prefs) {
            var platform = registry.get_platform (pref.platform);

            if (!(pref.platform in platform_settings)) {
                var settings = platform.get_settings ();
                var game_settings = get_platform (pref.platform);

                platform_settings[pref.platform] = settings;
                platform_game_settings[pref.platform] = game_settings;

                settings_to_platform[settings] = pref.platform;
                settings_to_platform[game_settings] = pref.platform;
            }

            register_platform_enum_setting (pref.platform, pref.key);
        }
    }

    private string get_prefixed_key (string key, Hs.Platform? platform) {
        if (platform == null)
            return key;

        var platform_id = PlatformRegistry.get_instance ().get_platform (platform).id;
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

    private void register_string_setting (string key) {
        assert (!(key in settings_data));

        settings_data[key] = { STRING };

        settings.changed[key].connect (update_setting);
        game_settings.changed[key].connect (update_setting);

        update_setting (key);
    }

    private void register_platform_enum_setting (Hs.Platform platform, string key) {
        var prefixed_key = get_prefixed_key (key, platform);
        assert (!(prefixed_key in settings_data));

        settings_data[prefixed_key] = { ENUM };

        platform_settings[platform].changed[key].connect (
            platform_settings_changed_cb
        );

        platform_game_settings[platform].changed[key].connect (
            platform_settings_changed_cb
        );

        platform_settings_changed_cb (platform_settings[platform], key);
    }

    private void setup_tv () {
        game_settings.changed["tv-defaults"].connect (update_tv);

        update_tv ();
    }

    private void update_tv () {
        update_setting ("tv-signal");
        update_setting ("tv-comb-filter");
        update_setting ("tv-brightness");
        update_setting ("tv-contrast");
        update_setting ("tv-sharpness");
        update_setting ("tv-saturation");
        update_setting ("tv-tint");
        update_setting ("tv-noise");

        update_setting ("crt-mask");
        update_setting ("crt-line-weight");
        update_setting ("crt-blending");
    }

    private void update_setting (string key) {
        changed[key] (key);
        notify_property (key);
    }

    private void platform_settings_changed_cb (Settings settings, string key) {
        var platform = settings_to_platform[settings];

        assert (platform != UNKNOWN);

        var prefixed_key = get_prefixed_key (key, platform);

        changed[prefixed_key] (prefixed_key);
    }

    public static File get_settings_dir () {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "settings");

        return File.new_for_path (save_dir_path);
    }

    public Settings? get_platform (Hs.Platform platform) {
        var id = PlatformRegistry.get_instance ().get_platform (platform).id;
        var schema = @"app.drey.Highscore.game.platforms.$id";

        return new Settings.with_backend (schema, backend);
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

    public int get_enum (string key, Hs.Platform? platform = null) {
        return_val_if_fail (get_setting_type (key, platform) == ENUM, 0);

        if (get_modified (key, platform))
            return get_game_settings_for_key (key, platform).get_enum (key);

        return get_settings (key, platform).get_enum (key);
    }

    public void set_enum (string key, int value, Hs.Platform? platform = null) {
        return_if_fail (get_setting_type (key, platform) == ENUM);

        get_game_settings_for_key (key, platform).set_enum (key, value);
    }

    public string get_string (string key, Hs.Platform? platform = null) {
        return_val_if_fail (get_setting_type (key, platform) == STRING, false);

        if (get_modified (key, platform))
            return get_game_settings_for_key (key, platform).get_string (key);

        return get_settings (key, platform).get_string (key);
    }

    public void set_string (string key, string value, Hs.Platform? platform = null) {
        return_if_fail (get_setting_type (key, platform) == STRING);

        get_game_settings_for_key (key, platform).set_string (key, value);
    }

    public bool get_modified (string key, Hs.Platform? platform = null) {
        return get_game_settings_for_key (key, platform).get_user_value (key) != null;
    }

    private int get_tv_enum (string key) {
        if (!tv_defaults)
            return game_settings.get_enum (key);

        return settings.get_enum (key);
    }

    private bool get_tv_boolean (string key) {
        if (!tv_defaults)
            return game_settings.get_boolean (key);

        return settings.get_boolean (key);
    }

    private double get_tv_double (string key) {
        if (!tv_defaults)
            return game_settings.get_double (key);

        return settings.get_double (key);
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

            settings.changed.connect (filter_settings_changed_cb);

            filter_settings[filter] = settings;
            settings_to_filter[settings] = filter;

            filter_settings_changed_cb (settings, "");
        }

        if (!(filter in filter_game_settings)) {
            var settings = new Settings.with_backend_and_path (
                "app.drey.Highscore.game.video-filter",
                backend,
                @"/app/drey/Highscore/game/video-filter/$filter/"
            );

            settings.changed.connect (filter_settings_changed_cb);

            filter_game_settings[filter] = settings;
            settings_to_filter[settings] = filter;

            filter_settings_changed_cb (settings, "");
        }
    }

    private void filter_settings_changed_cb (Settings settings, string key) {
        var filter = settings_to_filter[settings];

        assert (filter != null);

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
