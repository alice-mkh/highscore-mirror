// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Game : Object {
    public string title { get; construct set; }
    public string default_title { get; construct; }
    public string uid { get; construct; }
    public Platform platform { get; construct; }
    public GameMetadata? metadata { get; construct; }
    public DateTime? last_played { get; construct set; }
    public File? cover { get; set; }
    public bool starred { get; set; }
    public TimeSpan played_time { get; set; }

    public bool needs_rescan { get; set; }

    private Media[] media;

    public Library.DeferredAction deferred_action { get; set; }

    public signal void cover_changed ();
    public signal void presentation_platform_changed ();

    private DateTime? started_playing_at;
    private string? search_key;

    private GameSettings? settings;

    public Game (
        Media[] media,
        Platform platform,
        string uid,
        string title,
        string default_title,
        GameMetadata? metadata,
        DateTime? last_played,
        bool starred,
        TimeSpan played_time
    ) {
        Object (
            platform: platform,
            uid: uid,
            title: title,
            default_title: default_title,
            metadata: metadata,
            last_played: last_played,
            starred: starred,
            played_time: played_time
        );

        this.media = media;
    }

    construct {
        notify["cover"].connect (cover_changed_cb);
        notify["title"].connect (reset_search_key_cb);
    }

    public void populate_data_from_previous (Game game) {
        // Transfer over custom titles only
        if (game.title != game.default_title)
            title = game.title;

        last_played = game.last_played;
        starred = game.starred;
        played_time = game.played_time;
        cover = game.cover;
        started_playing_at = game.started_playing_at;
    }

    public Media[] get_media () {
        return media;
    }

    public bool matches_search_terms (string[] search_terms) {
        if (search_terms.length != 0)
            foreach (var term in search_terms)
                if (!(term.casefold () in title.casefold ()))
                    return false;

        return true;
    }

    public File[] get_all_files () {
        File[] ret = {};

        foreach (var m in media) {
            if (m.file != null)
                ret += m.file;

            if (m.extra_paths != null) {
                foreach (var path in m.extra_paths)
                    ret += File.new_for_path (path);
            }
        }

        if (cover != null)
            ret += cover;

        return ret;
    }

    public Platform get_effective_platform () {
        return platform.get_effective_platform (this);
    }

    public Platform get_presentation_platform () {
        return platform.get_presentation_platform (this);
    }

    public VideoFilterCategory get_filter_categories () {
        return platform.get_effective_filter_categories (this);
    }

    public void start_playing () {
        if (started_playing_at != null)
            return;

        started_playing_at = new DateTime.now_utc ();
    }

    public void stop_playing () {
        if (started_playing_at == null)
            return;

        update_played_time ();
        started_playing_at = null;
    }

    public void update_played_time () {
        if (started_playing_at == null)
            return;

        var current = new DateTime.now_utc ();
        var new_played_time = current.difference (started_playing_at);

        try {
            played_time += new_played_time;
            Library.get_instance ().update_played_time (this);
            started_playing_at = current;
        } catch (Error e) {
            critical ("Failed to add played time: %s", e.message);
        }
    }

    private void reset_search_key_cb () {
        search_key = null;
    }

    private void cover_changed_cb () {
        cover_changed ();
    }

    private void ensure_search_key () {
        if (search_key == null)
            search_key = TitleUtils.make_search_key (title);
    }

    public GameSettings get_settings () {
        if (settings == null)
            settings = new GameSettings (this);

        return settings;
    }

    public static uint hash (Game key) {
        return str_hash (key.uid);
    }

    public static bool equal (Game a, Game b) {
        if (a == b)
            return true;

        return str_equal (a.uid, b.uid);
    }

    public static int compare_id (Game a, Game b) {
        if (a == b)
            return 0;

        return strcmp (a.uid, b.uid);
    }

    public static int compare (Game a, Game b) {
        a.ensure_search_key ();
        b.ensure_search_key ();

        var ret = strcmp (a.search_key, b.search_key);
        if (ret != 0)
            return ret;

        ret = Platform.compare (a.platform, b.platform);
        if (ret != 0)
            return ret;

        return compare_id (a, b);
    }

    public static int compare_recent (Game a, Game b) {
        if (a.last_played == null && b.last_played == null)
            return 0;

        if (a.last_played == null)
            return 1;

        if (b.last_played == null)
            return -1;

        var ret = a.last_played.compare (b.last_played);
        if (ret != 0)
            return -ret;

        return 0;
    }
}

