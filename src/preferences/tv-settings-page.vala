// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/tv-settings-page.ui")]
public class Highscore.TVSettingsPage : Adw.NavigationPage {
    public Settings settings { get; construct; }
    public bool show_use_default { get; construct; }

    public TVSignal signal_type { get; set; }
    public double brightness { get; set; }
    public double contrast { get; set; }
    public double sharpness { get; set; }
    public double saturation { get; set; }
    public double tint { get; set; }

    public bool is_rgb { get; private set; }
    public bool use_defaults { get; set; }

    public TVSettingsPage (Settings settings, bool show_use_default) {
        Object (settings: settings, show_use_default: show_use_default);
    }

    construct {
        TVSignal.bind_settings (settings, "tv-signal", this, "signal-type", DEFAULT);

        settings.bind ("tv-brightness", this, "brightness", DEFAULT);
        settings.bind ("tv-contrast",   this, "contrast",   DEFAULT);
        settings.bind ("tv-sharpness",  this, "sharpness",  DEFAULT);
        settings.bind ("tv-saturation", this, "saturation", DEFAULT);
        settings.bind ("tv-tint",       this, "tint",       DEFAULT);

        if (show_use_default)
            settings.bind ("tv-defaults", this, "use-defaults", DEFAULT);

        notify["signal-type"].connect (update);

        update ();
    }

    private void update () {
        is_rgb = signal_type == TVSignal.RGB;
    }

    [GtkCallback]
    private string get_signal_name (TVSignal s) {
        return s.get_display_name ();
    }

    [GtkCallback]
    private void start_drag_cb (Gtk.Widget slider) {
        var dialog = get_ancestor (typeof (PreviewDialog)) as PreviewDialog;

        dialog.start_preview (slider);
    }

    [GtkCallback]
    private void stop_drag_cb () {
        var dialog = get_ancestor (typeof (PreviewDialog)) as PreviewDialog;

        dialog.stop_preview ();
    }
}
