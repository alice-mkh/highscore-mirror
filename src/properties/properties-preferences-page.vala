// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/properties/properties-preferences-page.ui")]
public class Highscore.PropertiesPreferencesPage : Adw.NavigationPage {
    [GtkChild]
    private unowned Gtk.Label description;
    [GtkChild]
    private unowned VolumeRow volume_row;
    [GtkChild]
    private unowned ResetSwitchRow load_state_on_startup_row;
    [GtkChild]
    private unowned Adw.PreferencesGroup console_video_group;
    [GtkChild]
    private unowned Adw.PreferencesGroup handheld_video_group;
    [GtkChild]
    private unowned Adw.ComboRow console_video_filter_row;
    [GtkChild]
    private unowned Gtk.Button console_video_filter_settings;
    [GtkChild]
    private unowned Adw.ComboRow handheld_video_filter_row;
    [GtkChild]
    private unowned Gtk.Button handheld_video_filter_settings;
    [GtkChild]
    private unowned Adw.ComboRow deinterlacing_row;
    [GtkChild]
    private unowned ResetSwitchRow crop_overscan_row;
    [GtkChild]
    private unowned ResetSwitchRow color_correction_row;
    [GtkChild]
    private unowned Adw.PreferencesGroup color_correction_group;
    [GtkChild]
    private unowned ResetSwitchRow interframe_blending_row;
    [GtkChild]
    private unowned PlaceholderModel console_video_filter_model;
    [GtkChild]
    private unowned PlaceholderModel handheld_video_filter_model;

    public Game game { get; construct; }
    public string console_video_filter { get; set; }
    public string handheld_video_filter { get; set; }

    private GameSettings game_settings;
    private bool block_changes;

    private Adw.ComboRow[] color_correction_rows;

    public PropertiesPreferencesPage (Game game) {
        Object (game: game);
    }

    construct {
        description.label = _("Override preferences for %s").printf (game.title);

        game_settings = new GameSettings (game);

        bind_volume (volume_row, "audio-volume", "audio-mute");
        bind_boolean_setting (load_state_on_startup_row, "load-state-on-startup");
        bind_boolean_setting (crop_overscan_row, "crop-overscan");
        bind_boolean_setting (color_correction_row, "color-correction");
        bind_boolean_setting (interframe_blending_row, "interframe-blending");

        bind_enum_setting (deinterlacing_row, "deinterlacing");

        game_settings.bind_property (
            "local-console-video-filter", this,
            "console-video-filter", SYNC_CREATE | BIDIRECTIONAL
        );
        notify["console-video-filter"].connect (update);

        game_settings.bind_property (
            "local-handheld-video-filter", this,
            "handheld-video-filter", SYNC_CREATE | BIDIRECTIONAL
        );
        notify["handheld-video-filter"].connect (update);

        game_settings.notify["color-correction"].connect (update);

        var categories = game.get_filter_categories ();

        if (categories == CONSOLE) {
            console_video_group.title = _("Video");
            handheld_video_group.visible = false;
        } else if (categories == HANDHELD) {
            handheld_video_group.title = _("Video");
            console_video_group.visible = false;
        }

        var color_correction_prefs = game.platform.get_color_correction_preferences (game);
        bool only_one_pref = color_correction_prefs.length () == 1;

        foreach (var pref in color_correction_prefs) {
            if (color_correction_rows == null)
                color_correction_rows = {};

            var row = new Adw.ComboRow () {
                expression = new Gtk.CClosureExpression (
                    typeof (string), null, {}, (Callback) get_color_correction_name, pref, null
                ),
                header_factory = WidgetUtils.create_separator_header_factory (),
                model = new PlaceholderModel (new Adw.EnumListModel (pref.value_type)),
            };

            if (only_one_pref) {
                row.title = _("Color Correction Mode");
                row.subtitle = pref.title;
            } else {
                row.title = pref.title;
            }

            bind_platform_enum_setting (row, pref.platform, pref.key);

            color_correction_rows += row;

            if (only_one_pref) {
                handheld_video_group.add (row);
            } else {
                color_correction_group.add (row);
                color_correction_group.visible = true;
            }
        }

        update ();
    }

    private static string get_color_correction_name (PlaceholderModel.Item item, ColorCorrectionPreference pref) {
        if (item.is_placeholder)
            return _("Use Default");

        var enum_item = item.object as Adw.EnumListItem;
        int value = enum_item.value;

        return pref.get_value_name (value);
    }

    private void update () {
        console_video_filter_row.selected = console_video_filter_model.find_item (
            console_video_filter, filter_find_func
        );

        handheld_video_filter_row.selected = handheld_video_filter_model.find_item (
            handheld_video_filter, filter_find_func
        );

        console_video_filter_settings.visible = VideoFilterUtils.get_filter_has_settings (console_video_filter);
        handheld_video_filter_settings.visible = VideoFilterUtils.get_filter_has_settings (handheld_video_filter);

        if (color_correction_rows != null) {
            bool supports_color_correction = false;

            var item = handheld_video_filter_row.selected_item as PlaceholderModel.Item;
            if (!item.is_placeholder) {
                var filter_item = item.object as VideoFilterModel.Item;
                supports_color_correction = filter_item.supports_color_correction;
            }

            foreach (var row in color_correction_rows)
                row.sensitive = game_settings.color_correction || !supports_color_correction;
        }
    }

    private static bool filter_find_func (string id, Object? object) {
        if (object == null)
            return id == "";

        var item = object as VideoFilterModel.Item;

        return item.id == id;
    }

    [GtkCallback]
    private VideoFilterModel.Item get_filter_item (VideoFilterModel.Item? item) {
        if (item != null)
            return item;

        return new VideoFilterModel.Item ("", _("Use Default"));
    }

    [GtkCallback]
    private string get_deinterlacing_mode_name (Adw.EnumListItem? item) {
        if (item == null)
            return _("Use Default");

        var mode = (DeinterlacingMode) item.value;

        return mode.get_display_name ();
    }

    private void bind_volume (VolumeRow row, string volume_key, string mute_key) {
        row.volume = game_settings.get_double (volume_key);
        row.mute = game_settings.get_boolean (mute_key);
        row.modified = game_settings.get_modified (volume_key) ||
                       game_settings.get_modified (mute_key);

        game_settings.changed[volume_key].connect (() => {
            block_changes = true;
            row.volume = game_settings.get_double (volume_key);
            row.modified = game_settings.get_modified (volume_key) ||
                           game_settings.get_modified (mute_key);
            block_changes = false;
        });

        game_settings.changed[mute_key].connect (() => {
            block_changes = true;
            row.mute = game_settings.get_boolean (mute_key);
            row.modified = game_settings.get_modified (volume_key) ||
                           game_settings.get_modified (mute_key);
            block_changes = false;
        });

        row.notify["volume"].connect (() => {
            if (block_changes)
                return;

            game_settings.set_double (volume_key, row.volume);
        });

        row.notify["mute"].connect (() => {
            if (block_changes)
                return;

            game_settings.set_boolean (mute_key, row.mute);
        });

        row.reset.connect (() => {
            game_settings.reset (volume_key);
            game_settings.reset (mute_key);
            row.modified = false;
        });
    }

    private void bind_boolean_setting (ResetSwitchRow row, string key) {
        row.active = game_settings.get_boolean (key);
        row.modified = game_settings.get_modified (key);

        game_settings.changed[key].connect (() => {
            block_changes = true;
            row.active = game_settings.get_boolean (key);
            row.modified = game_settings.get_modified (key);
            block_changes = false;
        });

        row.notify["active"].connect (() => {
            if (block_changes)
                return;

            game_settings.set_boolean (key, row.active);
        });

        row.reset.connect (() => {
            game_settings.reset (key);
            row.modified = false;
        });
    }

    private void bind_enum_setting (Adw.ComboRow row, string key) {
        int? value = game_settings.get_enum_local (key);
        if (value == null)
            row.selected = 0;
        else
            row.selected = 1 + (int) value;

        game_settings.changed[key].connect (() => {
            block_changes = true;

            int? v = game_settings.get_enum_local (key);
            if (v == null)
                row.selected = 0;
            else
                row.selected = 1 + (int) v;

            block_changes = false;
        });

        row.notify["selected"].connect (() => {
            if (block_changes)
                return;

            var item = row.selected_item as PlaceholderModel.Item;

            if (item.is_placeholder) {
                game_settings.reset (key);
            } else {
                var enum_item = item.object as Adw.EnumListItem;

                game_settings.set_enum (key, enum_item.value);
            }
        });
    }

    private void bind_platform_enum_setting (Adw.ComboRow row, Hs.Platform platform, string key) {
        int? value = game_settings.get_enum_local (key, platform);
        if (value == null)
            row.selected = 0;
        else
            row.selected = 1 + (int) value;

        var platform_id = PlatformRegistry.get_instance ().get_platform (platform).id;
        var prefixed_key = @"$platform_id:$key";

        game_settings.changed[prefixed_key].connect (() => {
            block_changes = true;

            int? v = game_settings.get_enum_local (key, platform);
            if (v == null)
                row.selected = 0;
            else
                row.selected = 1 + (int) v;

            block_changes = false;
        });

        row.notify["selected"].connect (() => {
            if (block_changes)
                return;

            var item = row.selected_item as PlaceholderModel.Item;

            if (item.is_placeholder) {
                game_settings.reset (key, platform);
            } else {
                var enum_item = item.object as Adw.EnumListItem;

                game_settings.set_enum (key, enum_item.value, platform);
            }
        });
    }

    private void show_settings_page (VideoFilterModel.Item item) {
        var settings = game_settings.get_game_settings ();
        Adw.NavigationPage page;

        if (VideoFilterUtils.is_tv_filter (item.id)) {
            var is_crt = VideoFilterUtils.is_crt_filter (item.id);

            page = new TVSettingsPage (settings, is_crt, true);
        } else {
            page = new VideoFilterSettingsPage (item.id, game);
        }

        WidgetUtils.push_page (this, page);
    }

    [GtkCallback]
    private void console_filter_settings_clicked_cb () {
        var item = console_video_filter_row.selected_item as PlaceholderModel.Item;
        if (item.is_placeholder)
            return;

        var filter_item = item.object as VideoFilterModel.Item;

        show_settings_page (filter_item);
    }

    [GtkCallback]
    private void handheld_filter_settings_clicked_cb () {
        var item = handheld_video_filter_row.selected_item as PlaceholderModel.Item;
        if (item.is_placeholder)
            return;

        var filter_item = item.object as VideoFilterModel.Item;

        show_settings_page (filter_item);
    }
}
