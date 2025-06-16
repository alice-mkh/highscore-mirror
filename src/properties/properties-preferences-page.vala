// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/properties/properties-preferences-page.ui")]
public class Highscore.PropertiesPreferencesPage : PropertiesPage {
    [GtkChild]
    private unowned Gtk.Label description;
    [GtkChild]
    private unowned ResetSwitchRow load_state_on_startup_row;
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
    private unowned ResetSwitchRow crop_overscan_row;
    [GtkChild]
    private unowned ResetSwitchRow color_correction_row;
    [GtkChild]
    private unowned ResetSwitchRow interframe_blending_row;
    [GtkChild]
    private unowned PlaceholderModel console_video_filter_model;
    [GtkChild]
    private unowned PlaceholderModel handheld_video_filter_model;
    [GtkChild]
    private unowned PlaceholderModel deinterlacing_model;

    public string console_video_filter { get; set; }
    public string handheld_video_filter { get; set; }
    public string deinterlacing { get; set; }

    private GameSettings game_settings;
    private bool block_active_changed;

    public PropertiesPreferencesPage (Game game) {
        Object (game: game);
    }

    construct {
        description.label = _("Override preferences for %s").printf (game.title);

        game_settings = new GameSettings (game);

        bind_boolean_setting (load_state_on_startup_row, "load-state-on-startup");
        bind_boolean_setting (crop_overscan_row, "crop-overscan");
        bind_boolean_setting (color_correction_row, "color-correction");
        bind_boolean_setting (interframe_blending_row, "interframe-blending");

        game_settings.bind_property (
            "local-console-video-filter", this,
            "console-video-filter", SYNC_CREATE | BIDIRECTIONAL
        );

        game_settings.bind_property (
            "local-handheld-video-filter", this,
            "handheld-video-filter", SYNC_CREATE | BIDIRECTIONAL
        );

        game_settings.bind_property (
            "local-deinterlacing", this,
            "deinterlacing", SYNC_CREATE | BIDIRECTIONAL
        );

        notify["console-video-filter"].connect (update);
        notify["handheld-video-filter"].connect (update);
        notify["deinterlacing"].connect (update);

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

        update ();
    }

    private void update () {
        console_video_filter_row.selected = console_video_filter_model.find_item (
            console_video_filter, filter_find_func
        );
        handheld_video_filter_row.selected = handheld_video_filter_model.find_item (
            handheld_video_filter, filter_find_func
        );
        deinterlacing_row.selected = deinterlacing_model.find_item (
            deinterlacing, deinterlacing_find_func
        );
    }

    private static bool filter_find_func (string id, Object? object) {
        if (object == null)
            return id == "";

        var item = object as VideoFilterModel.Item;

        return item.id == id;
    }

    private static bool deinterlacing_find_func (string id, Object? object) {
        if (object == null)
            return id == "default";

        var item = object as Adw.EnumListItem;
        var mode = (DeinterlacingMode) item.value;

        return mode.to_string () == id;
    }

    [GtkCallback]
    private VideoFilterModel.Item get_filter_item (VideoFilterModel.Item? item) {
        if (item != null)
            return item;

        return new VideoFilterModel.Item ("", _("Use Default"));
    }

    [GtkCallback]
    private string get_deinterlacing_mode_id (Adw.EnumListItem? item) {
        if (item == null)
            return "default";

        var mode = (DeinterlacingMode) item.value;

        return mode.to_string ();
    }

    [GtkCallback]
    private string get_deinterlacing_mode_name (Adw.EnumListItem? item) {
        if (item == null)
            return _("Use Default");

        var mode = (DeinterlacingMode) item.value;

        return mode.get_display_name ();
    }

    private void bind_boolean_setting (ResetSwitchRow row, string key) {
        row.active = game_settings.get_boolean (key);
        row.modified = game_settings.get_modified (key);

        game_settings.changed.connect ((changed_key) => {
            if (changed_key != key)
                return;

            block_active_changed = true;
            row.active = game_settings.get_boolean (key);
            row.modified = game_settings.get_modified (key);
            block_active_changed = false;
        });

        row.notify["active"].connect (() => {
            if (block_active_changed)
                return;

            game_settings.set_boolean (key, row.active);
        });

        row.reset.connect (() => {
            game_settings.reset (key);
            row.modified = false;
        });
    }
}
