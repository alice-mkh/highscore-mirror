// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.Platform : Object {
    public Hs.Platform platform { get; protected set; }
    public string id { get; protected set; }
    public string name { get; protected set; }

    public string icon_name { get; protected set; }

    public VideoFilterCategory filter_categories { get; protected set; default = 0; }

    public Platform parent { get; protected set; }
    public Platform guest { get; private set; }

    private string[] mime_types;
    private string[] extensions;

    private ColorCorrectionPreference[] color_correction_preferences;
    private Platform[] adapter_platforms;

    construct {
        color_correction_preferences = {};
        adapter_platforms = {};
    }

    protected void set_mime_types (string[] mime_types) {
        this.mime_types = mime_types;
    }

    protected void set_extensions (string[] extensions) {
        this.extensions = extensions;
    }

    public void add_adapter_platform (Platform platform) {
        adapter_platforms += platform;

        platform.guest = this;
    }

    public Platform[] get_adapter_platforms () {
        return adapter_platforms;
    }

    public virtual Platform get_effective_platform (Game game) {
        return game.platform;
    }

    protected void add_color_correction_preference (ColorCorrectionPreference pref) {
        color_correction_preferences += pref;
    }

    public abstract PlatformControls create_controls ();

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

    public ColorCorrectionPreference[] get_color_correction_preferences () {
        return color_correction_preferences;
    }

    public List<ColorCorrectionPreference> get_color_correction_preferences_sorted () {
        var result = new List<ColorCorrectionPreference> ();

        var prefs = get_color_correction_preferences ();
        if (prefs == null)
            return result;

        foreach (var pref in prefs)
            result.prepend (pref);

        result.sort (ColorCorrectionPreference.compare);

        return result;
    }

    public string[] get_mime_types () {
        return mime_types;
    }

    public string[] get_extensions () {
        return extensions;
    }

    public Platform[] get_parents () {
        Platform[] ret = {};

        var p = this;
        while (p.parent != null) {
            p = p.parent;
            ret += p;
        }

        return ret;
    }

    public Platform get_first_parent () {
        var p = this;
        while (p.parent != null)
            p = p.parent;

        return p;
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

    public static int compare (Platform a, Platform b) {
        return a.name.collate (b.name);
    }

    public static int compare_id (Platform a, Platform b) {
        return strcmp (a.id, b.id);
    }
}
