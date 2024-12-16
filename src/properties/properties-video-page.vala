// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/properties/properties-video-page.ui")]
public class Highscore.PropertiesVideoPage : PropertiesPage {
    public string video_filter { get; set; }
    public bool interframe_blending { get; set; }

    [GtkChild]
    private unowned Gtk.Label description;
    [GtkChild]
    private unowned Adw.ComboRow video_filter_row;
    [GtkChild]
    private unowned VideoFilterModel video_filter_model;

    private GameSettings game_settings;
    private Settings settings;

    public PropertiesVideoPage (Game game) {
        Object (game: game);
    }

    construct {
        game_settings = new GameSettings (game);
        settings = game_settings.get_common ();

        settings.bind ("video-filter", this, "video-filter", DEFAULT);
        settings.bind ("interframe-blending", this, "interframe-blending", DEFAULT);

        video_filter_row.selected = video_filter_model.find_by_id (video_filter);

        notify["video-filter"].connect (() => {
            video_filter_row.selected = video_filter_model.find_by_id (video_filter);
        });

        description.label = _("Change preferences for %s").printf (game.title);
    }
}
