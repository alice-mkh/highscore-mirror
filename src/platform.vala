// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.Platform : Object {
    public Hs.Platform platform { get; protected set; }
    public string id { get; protected set; }
    public string name { get; protected set; }
    public string icon_name { get; protected set; }

    public string[] mime_types { get; protected set; }
    public string[] extensions { get; protected set; }

    public VideoFilterCategory filter_categories { get; protected set; default = 0; }
    public VideoFilterPlatform filter_platform { get; protected set; default = UNKNOWN; }

    public bool is_adapter { get; private set; }

#if APP
    private ColorCorrectionPreference[] color_correction_preferences;
#endif
    private Platform[] adapter_platforms;

    construct {
#if APP
        color_correction_preferences = {};
#endif
        adapter_platforms = {};
    }

#if APP
    public abstract PlatformControllerSet create_controller_set (Game? game);

    public virtual FirmwareList? create_firmware_list () {
        return null;
    }

    public virtual GameMetadata? create_metadata () {
        return null;
    }

    public virtual GameParser create_parser (File file) {
        return new GameParser (this, file);
    }

    public virtual PlatformPerformanceGroup? create_performance_group () {
        return null;
    }

    public virtual PlatformProperties? create_properties (Game game) {
        return null;
    }

    public virtual RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }

    public virtual ScreenSet? create_screen_set (
        ScreenSet.Mode mode,
        Game game,
        Runner? runner,
        Snapshot? snapshot
    ) requires (runner != null || snapshot != null) {
        return new ScreenSet (mode, game, runner, snapshot);
    }

    public virtual SnapshotPlatformMetadata? create_snapshot_metadata () {
        return null;
    }

    public virtual async Object? create_proxy (DBusConnection connection, string path) throws Error {
        return null;
    }
#endif

#if RUNNER
    public virtual uint register_server (Runner runner, DBusConnection connection, string path) throws Error {
        return 0;
    }
#endif

#if APP
    public virtual Platform get_effective_platform (Game game) {
        return game.platform;
    }

    public virtual Platform get_presentation_platform (Game game) {
        return game.platform;
    }

    public virtual VideoFilterCategory get_effective_filter_categories (Game game) {
        return filter_categories;
    }

    protected void add_color_correction_preference (ColorCorrectionPreference pref) {
        color_correction_preferences += pref;
    }

    protected ColorCorrectionPreference? get_color_correction_preference (Hs.Platform platform, string key) {
        foreach (var pref in color_correction_preferences) {
            if (pref.platform == platform && pref.key == key)
                return pref;
        }

        return null;
    }

    public virtual ColorCorrectionPreference[] get_effective_color_correction_preferences (Game game) {
        return color_correction_preferences;
    }

    public virtual PlatformController[] get_available_controllers (Game game) {
        PlatformController[] ret = {};

        var controller_set = create_controller_set (game);
        foreach (var controller in controller_set.get_controllers ())
            ret += controller;

        foreach (var adapter in adapter_platforms) {
            controller_set = adapter.create_controller_set (game);
            foreach (var controller in controller_set.get_controllers ())
                ret += controller;
        }

        return ret;
    }

    public virtual string? get_effective_controller (Game game) {
        return null;
    }

    public List<ColorCorrectionPreference> get_all_color_correction_preferences () {
        var result = new List<ColorCorrectionPreference> ();

        foreach (var pref in color_correction_preferences)
            result.prepend (pref);

        result.sort (ColorCorrectionPreference.compare);

        return result;
    }

    public List<ColorCorrectionPreference> get_color_correction_preferences (Game game) {
        var result = new List<ColorCorrectionPreference> ();
        var prefs = get_effective_color_correction_preferences (game);

        foreach (var pref in prefs)
            result.prepend (pref);

        result.sort (ColorCorrectionPreference.compare);

        return result;
    }
#endif

    public void add_adapter_platform (Platform platform) {
        adapter_platforms += platform;

        platform.is_adapter = true;
    }

    public Platform[] get_adapter_platforms () {
        return adapter_platforms;
    }

    public Settings get_settings () {
        return new Settings (@"app.drey.Highscore.platforms.$id");
    }

    public static uint hash (Platform platform) {
        return int_hash (platform.platform);
    }

    public static bool equal (Platform a, Platform b) {
        return a == b || a.platform == b.platform;
    }

    public static int compare_name (Platform a, Platform b) {
        return a.name.collate (b.name);
    }

    public static int compare (Platform a, Platform b) {
        return strcmp (a.id, b.id);
    }
}
