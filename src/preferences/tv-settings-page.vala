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

    public bool enable_tint { get; private set; }
    public bool use_defaults { get; set; }

    [GtkChild]
    private unowned Adw.ComboRow signal_row;

    public TVSettingsPage (Settings settings, bool show_use_default) {
        Object (settings: settings, show_use_default: show_use_default);
    }

    construct {
        string[] signal_names = {};

        foreach (var s in TVSignal.all ())
            signal_names += s.get_display_name ();

        signal_row.model = new Gtk.StringList (signal_names);

        TVSignal.bind_settings (settings, "tv-signal", this, "signal-type", DEFAULT);

        settings.bind ("tv-brightness", this, "brightness", DEFAULT);
        settings.bind ("tv-contrast",   this, "contrast",   DEFAULT);
        settings.bind ("tv-sharpness",  this, "sharpness",  DEFAULT);
        settings.bind ("tv-saturation", this, "saturation", DEFAULT);
        settings.bind ("tv-tint",       this, "tint",       DEFAULT);

        if (show_use_default)
            settings.bind ("tv-defaults", this, "use-defaults", DEFAULT);

        notify["signal-type"].connect (update);
        notify["brightness"].connect (update);
        notify["contrast"].connect (update);
        notify["sharpness"].connect (update);
        notify["saturation"].connect (update);
        notify["tint"].connect (update);

        update ();
    }

    private void update () {
        enable_tint = settings.get_enum ("tv-signal") != TVSignal.COMPONENT;
    }
}
