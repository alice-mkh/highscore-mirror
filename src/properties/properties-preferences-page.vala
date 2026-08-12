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
    private unowned ResetComboRow console_video_filter_row;
    [GtkChild]
    private unowned Gtk.Button console_video_filter_settings;
    [GtkChild]
    private unowned ResetComboRow handheld_video_filter_row;
    [GtkChild]
    private unowned Gtk.Button handheld_video_filter_settings;
    [GtkChild]
    private unowned ResetComboRow deinterlacing_row;
    [GtkChild]
    private unowned ResetSwitchRow crop_overscan_row;
    [GtkChild]
    private unowned ResetSwitchRow color_correction_row;
    [GtkChild]
    private unowned Adw.PreferencesGroup color_correction_group;
    [GtkChild]
    private unowned ResetSwitchRow interframe_blending_row;

    public Game game { get; construct; }
    public bool modified { get; private set; }

    private GameSettings game_settings;
    private bool block_changes;

    private ResetComboRow[] color_correction_rows;
    private SettingData[] all_settings;

    private struct SettingData {
        ResetRow row;
        string key;
        Hs.Platform? platform;
        ulong changed_id;
    }

    public PropertiesPreferencesPage (Game game) {
        Object (game: game);
    }

    construct {
        color_correction_rows = {};
        all_settings = {};

        description.label = _("Override preferences for %s").printf (game.title);

        game_settings = game.get_settings ();

        bind_volume (volume_row, "audio-volume", "audio-mute");
        bind_boolean_setting (load_state_on_startup_row, "load-state-on-startup");

        bind_filter_setting (console_video_filter_row, console_video_filter_settings, "console-video-filter");
        bind_enum_setting (deinterlacing_row, "deinterlacing");
        bind_boolean_setting (crop_overscan_row, "crop-overscan");

        bind_filter_setting (handheld_video_filter_row, handheld_video_filter_settings, "handheld-video-filter");
        bind_boolean_setting (color_correction_row, "color-correction");

        bind_boolean_setting (interframe_blending_row, "interframe-blending");

        game_settings.notify["handheld-video-filter"].connect (update_color_correction);
        game_settings.notify["color-correction"].connect (update_color_correction);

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
            var row = new ResetComboRow () {
                expression = new Gtk.CClosureExpression (
                    typeof (string), null, {}, (Callback) get_color_correction_name, pref, null
                ),
                header_factory = WidgetUtils.create_separator_header_factory (),
                model = new Adw.EnumListModel (pref.value_type),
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

        update_color_correction ();
        update_modified ();
    }

    static construct {
        install_action ("preferences.reset", null, widget => {
            var self = widget as PropertiesPreferencesPage;

            self.reset_all ();
        });
    }

    ~PropertiesPreferencesPage () {
        game_settings.notify["handheld-video-filter"].disconnect (update_color_correction);
        game_settings.notify["color-correction"].disconnect (update_color_correction);

        foreach (var setting in all_settings)
            game_settings.disconnect (setting.changed_id);
    }

    private static string get_color_correction_name (Adw.EnumListItem item, ColorCorrectionPreference pref) {
        return pref.get_value_name (item.value);
    }

    private void update_color_correction () {
        if (color_correction_rows != null) {
            bool supports_color_correction = false;

            var item = handheld_video_filter_row.selected_item as VideoFilterModel.Item;
            supports_color_correction = item.supports_color_correction;

            foreach (var row in color_correction_rows)
                row.sensitive = game_settings.color_correction || !supports_color_correction;
        }
    }

    [GtkCallback]
    private string get_deinterlacing_mode_name (DeinterlacingMode mode) {
        return mode.get_display_name ();
    }

    private inline void add_setting (ResetRow row, string key, Hs.Platform? platform, ulong handler) {
        SettingData data = { row, key, platform, handler };

        all_settings += data;

        row.reset.connect (() => {
            game_settings.reset (key, platform);
            row.modified = false;
        });

        row.notify["modified"].connect (update_modified);
    }

    private void bind_volume (VolumeRow row, string volume_key, string mute_key) {
        row.volume = game_settings.get_double (volume_key);
        row.mute = game_settings.get_boolean (mute_key);
        row.modified = game_settings.get_modified (volume_key) ||
                       game_settings.get_modified (mute_key);

        ulong volume_changed_id = game_settings.changed[volume_key].connect (() => {
            block_changes = true;
            row.volume = game_settings.get_double (volume_key);
            row.modified = game_settings.get_modified (volume_key) ||
                           game_settings.get_modified (mute_key);
            block_changes = false;
        });

        ulong mute_changed_id = game_settings.changed[mute_key].connect (() => {
            block_changes = true;
            row.mute = game_settings.get_boolean (mute_key);
            row.modified = game_settings.get_modified (volume_key) ||
                           game_settings.get_modified (mute_key);
            block_changes = false;
        });

        add_setting (row, volume_key, null, volume_changed_id);
        add_setting (row, mute_key, null, mute_changed_id);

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
    }

    private void bind_boolean_setting (ResetSwitchRow row, string key) {
        row.active = game_settings.get_boolean (key);
        row.modified = game_settings.get_modified (key);

        ulong changed_id = game_settings.changed[key].connect (() => {
            block_changes = true;
            row.active = game_settings.get_boolean (key);
            row.modified = game_settings.get_modified (key);
            block_changes = false;
        });

        add_setting (row, key, null, changed_id);

        row.notify["active"].connect (() => {
            if (block_changes)
                return;

            game_settings.set_boolean (key, row.active);
        });
    }

    private void bind_enum_setting (ResetComboRow row, string key) {
        row.selected = game_settings.get_enum (key);
        row.modified = game_settings.get_modified (key);

        ulong changed_id = game_settings.changed[key].connect (() => {
            block_changes = true;
            row.selected = game_settings.get_enum (key);
            row.modified = game_settings.get_modified (key);
            block_changes = false;
        });

        add_setting (row, key, null, changed_id);

        row.notify["selected"].connect (() => {
            if (block_changes)
                return;

            var item = row.selected_item as Adw.EnumListItem;

            game_settings.set_enum (key, item.value);
        });
    }

    private void bind_filter_setting (ResetComboRow row, Gtk.Button settings_button, string key) {
        var model = row.model as VideoFilterModel;

        row.selected = model.find_by_id (game_settings.get_string (key));
        row.modified = game_settings.get_modified (key);

        var item = row.selected_item as VideoFilterModel.Item;
        settings_button.visible = VideoFilterUtils.get_filter_has_settings (item.id);

        ulong changed_id = game_settings.changed[key].connect (() => {
            block_changes = true;

            row.selected = model.find_by_id (game_settings.get_string (key));
            row.modified = game_settings.get_modified (key);

            var item2 = row.selected_item as VideoFilterModel.Item;
            settings_button.visible = VideoFilterUtils.get_filter_has_settings (item2.id);

            block_changes = false;
        });

        add_setting (row, key, null, changed_id);

        row.notify["selected"].connect (() => {
            if (block_changes)
                return;

            var item2 = row.selected_item as VideoFilterModel.Item;
            game_settings.set_string (key, item2.id);
        });

        row.reset.connect (() => {
            var item2 = row.selected_item as VideoFilterModel.Item;
            settings_button.visible = VideoFilterUtils.get_filter_has_settings (item2.id);
        });
    }

    private void bind_platform_enum_setting (ResetComboRow row, Hs.Platform platform, string key) {
        row.selected = game_settings.get_enum (key, platform);
        row.modified = game_settings.get_modified (key, platform);

        var platform_id = PlatformRegistry.get_instance ().get_platform (platform).id;
        var prefixed_key = @"$platform_id:$key";

        ulong changed_id = game_settings.changed[prefixed_key].connect (() => {
            block_changes = true;
            row.selected = game_settings.get_enum (key, platform);
            row.modified = game_settings.get_modified (key, platform);
            block_changes = false;
        });

        add_setting (row, key, platform, changed_id);

        row.notify["selected"].connect (() => {
            if (block_changes)
                return;

            var item = row.selected_item as Adw.EnumListItem;

            game_settings.set_enum (key, item.value, platform);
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
        var item = console_video_filter_row.selected_item as VideoFilterModel.Item;

        show_settings_page (item);
    }

    [GtkCallback]
    private void handheld_filter_settings_clicked_cb () {
        var item = handheld_video_filter_row.selected_item as VideoFilterModel.Item;

        show_settings_page (item);
    }

    private void update_modified () {
        bool modified = false;

        foreach (var setting in all_settings) {
            if (setting.row.modified) {
                modified = true;
                break;
            }
        }

        this.modified = modified;
        action_set_enabled ("preferences.reset", modified);
    }

    private void reset_all () {
        foreach (var setting in all_settings) {
            game_settings.reset (setting.key, setting.platform);
            setting.row.modified = false;
        }
    }
}
