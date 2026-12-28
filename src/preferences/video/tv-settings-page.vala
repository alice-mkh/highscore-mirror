// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/video/tv-settings-page.ui")]
public class Highscore.TVSettingsPage : Adw.NavigationPage {
    public Settings settings { get; construct; }
    public bool is_crt { get; construct; }
    public bool show_use_default { get; construct; }

    public TVSignal signal_type { get; set; }
    public bool comb_filter { get; set; }
    public double brightness { get; set; }
    public double contrast { get; set; }
    public double sharpness { get; set; }
    public double saturation { get; set; }
    public double tint { get; set; }
    public double noise { get; set; }
    public CRTMask crt_mask { get; set; }
    public double crt_line_weight { get; set; }
    public double crt_blending { get; set; }

    public bool is_rf { get; private set; }
    public bool is_composite { get; private set; }
    public bool is_rgb { get; private set; }
    public bool use_defaults { get; set; }

    public TVSettingsPage (Settings settings, bool is_crt, bool show_use_default) {
        Object (settings: settings, is_crt: is_crt, show_use_default: show_use_default);
    }

    construct {
        settings.bind ("tv-signal",       this, "signal-type",     DEFAULT);
        settings.bind ("tv-comb-filter",  this, "comb-filter",     DEFAULT);
        settings.bind ("tv-brightness",   this, "brightness",      DEFAULT);
        settings.bind ("tv-contrast",     this, "contrast",        DEFAULT);
        settings.bind ("tv-sharpness",    this, "sharpness",       DEFAULT);
        settings.bind ("tv-saturation",   this, "saturation",      DEFAULT);
        settings.bind ("tv-tint",         this, "tint",            DEFAULT);
        settings.bind ("tv-noise",        this, "noise",           DEFAULT);
        settings.bind ("crt-mask",        this, "crt-mask",        DEFAULT);
        settings.bind ("crt-line-weight", this, "crt-line-weight", DEFAULT);
        settings.bind ("crt-blending",    this, "crt-blending",    DEFAULT);

        if (show_use_default)
            settings.bind ("tv-defaults", this, "use-defaults", DEFAULT);

        notify["signal-type"].connect (update);
        notify["comb-filter"].connect (update);
        notify["brightness"].connect (update);
        notify["contrast"].connect (update);
        notify["sharpness"].connect (update);
        notify["saturation"].connect (update);
        notify["tint"].connect (update);
        notify["noise"].connect (update);
        notify["crt-mask"].connect (update);
        notify["crt-line-weight"].connect (update);
        notify["crt-blending"].connect (update);

        update ();
    }

    static construct {
        install_action ("filter.reset", null, widget => {
            var self = widget as TVSettingsPage;

            self.settings.reset ("tv-signal");
            self.settings.reset ("tv-comb-filter");
            self.settings.reset ("tv-brightness");
            self.settings.reset ("tv-contrast");
            self.settings.reset ("tv-sharpness");
            self.settings.reset ("tv-saturation");
            self.settings.reset ("tv-tint");
            self.settings.reset ("tv-noise");
            self.settings.reset ("crt-mask");
            self.settings.reset ("crt-line-weight");
            self.settings.reset ("crt-blending");
        });
    }

    private void update () {
        is_rf = signal_type == RF;
        is_composite = signal_type == RF || signal_type == COMPOSITE;
        is_rgb = signal_type == RGB;

        action_set_enabled (
            "filter.reset",
            settings.get_user_value ("tv-signal") != null ||
            settings.get_user_value ("tv-comb-filter") != null ||
            settings.get_user_value ("tv-brightness") != null ||
            settings.get_user_value ("tv-contrast") != null ||
            settings.get_user_value ("tv-sharpness") != null ||
            settings.get_user_value ("tv-saturation") != null ||
            settings.get_user_value ("tv-tint") != null ||
            settings.get_user_value ("tv-noise") != null ||
            settings.get_user_value ("crt-mask") != null ||
            settings.get_user_value ("crt-line-weight") != null ||
            settings.get_user_value ("crt-blending") != null
        );

        var dialog = get_ancestor (typeof (PropertiesDialog));
        if (unlikely (dialog != null)) {
            var props = dialog as PropertiesDialog;

            props.resize ();
        }
    }

    [GtkCallback]
    private string get_signal_name (TVSignal s) {
        return s.get_display_name ();
    }

    [GtkCallback]
    private string get_mask_name (CRTMask mask) {
        return mask.get_display_name ();
    }
}
