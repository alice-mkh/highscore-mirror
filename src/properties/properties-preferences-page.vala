// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/properties/properties-preferences-page.ui")]
public class Highscore.PropertiesPreferencesPage : PropertiesPage {
    [GtkChild]
    private unowned Gtk.Label description;
    [GtkChild]
    private unowned Adw.PreferencesGroup console_video_group;
    [GtkChild]
    private unowned Adw.PreferencesGroup handheld_video_group;
    [GtkChild]
    private unowned Adw.ComboRow console_video_filter_row;
    [GtkChild]
    private unowned Adw.ComboRow handheld_video_filter_row;
    [GtkChild]
    private unowned Adw.ComboRow deinterlacing_row;
    [GtkChild]
    private unowned VideoFilterModel console_video_filter_model;
    [GtkChild]
    private unowned VideoFilterModel handheld_video_filter_model;
    [GtkChild]
    private unowned DeinterlacingModeModel deinterlacing_model;

    public bool load_state_on_startup { get; set; }
    public bool load_state_on_startup_modified { get; set; }

    public string console_video_filter { get; set; }
    public string deinterlacing { get; set; }
    public bool crop_overscan { get; set; }
    public bool crop_overscan_modified { get; set; }

    public string handheld_video_filter { get; set; }
    public bool color_correction { get; set; }
    public bool color_correction_modified { get; set; }

    public bool interframe_blending { get; set; }
    public bool interframe_blending_modified { get; set; }

    private GameSettings game_settings;

    public PropertiesPreferencesPage (Game game) {
        Object (game: game);
    }

    construct {
        description.label = _("Change preferences for %s").printf (game.title);

        game_settings = new GameSettings (game);

        game_settings.bind_property (
            "load-state-on-startup", this,
            "load-state-on-startup", SYNC_CREATE | BIDIRECTIONAL
        );

        game_settings.bind_property (
            "load-state-on-startup-modified", this,
            "load-state-on-startup-modified", SYNC_CREATE
        );

        game_settings.bind_property (
            "local-console-video-filter", this,
            "console-video-filter", SYNC_CREATE | BIDIRECTIONAL
        );

        game_settings.bind_property (
            "local-deinterlacing", this,
            "deinterlacing", SYNC_CREATE | BIDIRECTIONAL
        );

        game_settings.bind_property (
            "crop-overscan", this,
            "crop-overscan", SYNC_CREATE | BIDIRECTIONAL
        );

        game_settings.bind_property (
            "crop-overscan-modified", this,
            "crop-overscan-modified", SYNC_CREATE
        );

        game_settings.bind_property (
            "local-handheld-video-filter", this,
            "handheld-video-filter", SYNC_CREATE | BIDIRECTIONAL
        );

        game_settings.bind_property (
            "color-correction", this,
            "color-correction", SYNC_CREATE | BIDIRECTIONAL
        );

        game_settings.bind_property (
            "color-correction-modified", this,
            "color-correction-modified", SYNC_CREATE
        );

        game_settings.bind_property (
            "interframe-blending", this,
            "interframe-blending", SYNC_CREATE | BIDIRECTIONAL
        );

        game_settings.bind_property (
            "interframe-blending-modified", this,
            "interframe-blending-modified", SYNC_CREATE
        );

        console_video_filter_row.selected = console_video_filter_model.find_by_id (console_video_filter);
        handheld_video_filter_row.selected = handheld_video_filter_model.find_by_id (handheld_video_filter);
        deinterlacing_row.selected = deinterlacing_model.find_by_id (deinterlacing);

        notify["console-video-filter"].connect (() => {
            console_video_filter_row.selected = console_video_filter_model.find_by_id (console_video_filter);
        });

        notify["handheld-video-filter"].connect (() => {
            handheld_video_filter_row.selected = handheld_video_filter_model.find_by_id (handheld_video_filter);
        });

        notify["deinterlacing"].connect (() => {
            deinterlacing_row.selected = deinterlacing_model.find_by_id (deinterlacing);
        });

        var categories = game.platform.filter_categories;
        if (categories == 0 && game.platform.parent != null)
            categories = game.platform.parent.filter_categories;

        if (categories == CONSOLE) {
            console_video_group.title = _("Video");
            handheld_video_group.visible = false;
        } else if (categories == HANDHELD) {
            handheld_video_group.title = _("Video");
            console_video_group.visible = false;
        }
    }

    [GtkCallback]
    private void reset_load_state_on_startup () {
        game_settings.reset_load_state_on_startup ();
    }

    [GtkCallback]
    private void reset_crop_overscan () {
        game_settings.reset_crop_overscan ();
    }

    [GtkCallback]
    private void reset_color_correction () {
        game_settings.reset_color_correction ();
    }

    [GtkCallback]
    private void reset_interframe_blending () {
        game_settings.reset_interframe_blending ();
    }
}
