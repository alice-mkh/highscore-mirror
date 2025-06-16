// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/preferences-video-page.ui")]
public class Highscore.PreferencesVideoPage : PreferencesPage {
    public string console_video_filter { get; set; }
    public bool crop_overscan { get; set; }
    public DeinterlacingMode deinterlacing { get; set; }

    public string handheld_video_filter { get; set; }
    public bool color_correction { get; set; }

    public bool interframe_blending { get; set; }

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
    private unowned Adw.EnumListModel deinterlacing_model;

    private Settings settings;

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

        update ();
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
    }
}
