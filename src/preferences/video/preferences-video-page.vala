// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/video/preferences-video-page.ui")]
public class Highscore.PreferencesVideoPage : PreferencesPage {
    public string console_video_filter { get; set; }
    public bool crop_overscan { get; set; }
    public DeinterlacingMode deinterlacing { get; set; }

    public string handheld_video_filter { get; set; }
    public bool color_correction { get; set; }

    public bool interframe_blending { get; set; }

    [GtkChild]
    private unowned Adw.NavigationView nav_view;
    [GtkChild]
    private unowned Adw.ComboRow console_video_filter_row;
    [GtkChild]
    private unowned Adw.ComboRow handheld_video_filter_row;
    [GtkChild]
    private unowned Gtk.Button console_video_filter_settings;
    [GtkChild]
    private unowned Gtk.Button handheld_video_filter_settings;
    [GtkChild]
    private unowned Adw.ComboRow deinterlacing_row;
    [GtkChild]
    private unowned Adw.ExpanderRow color_correction_row;
    [GtkChild]
    private unowned VideoFilterModel console_video_filter_model;
    [GtkChild]
    private unowned VideoFilterModel handheld_video_filter_model;
    [GtkChild]
    private unowned Adw.EnumListModel deinterlacing_model;

    private Settings settings;
    private Settings[] platform_settings;

    private Binding? color_correction_binding;

    construct {
        settings = new Settings ("app.drey.Highscore");

        settings.bind ("console-video-filter", this, "console-video-filter", DEFAULT);
        settings.bind ("crop-overscan", this, "crop-overscan", DEFAULT);
        settings.bind ("deinterlacing", this, "deinterlacing", DEFAULT);

        settings.bind ("handheld-video-filter", this, "handheld-video-filter", DEFAULT);
        settings.bind ("color-correction", this, "color-correction", DEFAULT);

        settings.bind ("interframe-blending", this, "interframe-blending", DEFAULT);

        DeinterlacingMode.bind_settings (settings, "deinterlacing", this, "deinterlacing", DEFAULT);

        notify["console-video-filter"].connect (update);
        notify["handheld-video-filter"].connect (update);
        notify["deinterlacing"].connect (update);
        notify["color-correction"].connect (update);

        update ();

        platform_settings = {};

        var register = PlatformRegister.get_instance ();
        var color_correction_prefs = register.list_color_correction_preferences ();

        foreach (var pref in color_correction_prefs) {
            var platform = register.get_platform (pref.platform);
            var settings = platform.get_settings ();

            platform_settings += settings;

            var row = new Adw.ComboRow () {
                title = pref.title,
                expression = new Gtk.CClosureExpression (
                    typeof (string), null, {}, (Callback) get_color_correction_name, pref, null
                ),
                model = new Adw.EnumListModel (pref.value_type),
            };

            pref.bind_settings (settings, row, "selected", DEFAULT);

            color_correction_row.add_row (row);
        }
    }

    public override void reset () {
        nav_view.pop_to_tag ("root");
    }

    private static string get_color_correction_name (Adw.EnumListItem item, ColorCorrectionPreference pref) {
        return pref.get_value_name (item.value);
    }

    [GtkCallback]
    private string get_deinterlacing_mode_name (DeinterlacingMode mode) {
        return mode.get_display_name ();
    }

    private void update () {
        console_video_filter_row.selected = console_video_filter_model.find_by_id (
            console_video_filter
        );
        handheld_video_filter_row.selected = handheld_video_filter_model.find_by_id (
            handheld_video_filter
        );
        deinterlacing_row.selected = deinterlacing_model.find_position ((int) deinterlacing);

        console_video_filter_settings.visible = VideoFilterUtils.get_filter_has_settings (console_video_filter);
        handheld_video_filter_settings.visible = VideoFilterUtils.get_filter_has_settings (handheld_video_filter);

        var item = handheld_video_filter_row.selected_item as VideoFilterModel.Item;

        if (item.supports_color_correction) {
            color_correction_row.show_enable_switch = true;

            if (color_correction_binding == null) {
                color_correction_binding = bind_property (
                    "color-correction", color_correction_row,
                    "enable-expansion", SYNC_CREATE | BIDIRECTIONAL
                );
            }
        } else {
            if (color_correction_binding != null) {
                color_correction_binding.unbind ();
                color_correction_binding = null;
            }

            color_correction_row.enable_expansion = true;
            color_correction_row.expanded = true;
            color_correction_row.show_enable_switch = false;
        }
    }

    private void show_settings_page (VideoFilterModel.Item item) {
        Adw.NavigationPage page;

        if (VideoFilterUtils.is_tv_filter (item.id))
            page = new TVSettingsPage (settings, false);
        else if (VideoFilterUtils.is_lcd_filter (item.id))
            page = new LCDSettingsPage (settings, false);
        else
            page = new VideoFilterSettingsPage (item.id, null);

        nav_view.push (page);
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
}
