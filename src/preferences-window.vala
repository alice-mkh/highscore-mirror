// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/preferences-window.ui")]
public class Highscore.PreferencesWindow : Adw.PreferencesWindow {
    public bool pause_when_inactive { get; set; }
    public bool bilinear_filtering { get; set; }
    public bool interframe_blending { get; set; }

    private Settings settings;

    public PreferencesWindow (Gtk.Window parent_window) {
        Object (transient_for: parent_window);
    }

    construct {
        settings = new Settings ("org.gnome.World.Highscore2");

        settings.bind ("pause-when-inactive", this, "pause-when-inactive", DEFAULT);
        settings.bind ("bilinear-filtering", this, "bilinear-filtering", DEFAULT);
        settings.bind ("interframe-blending", this, "interframe-blending", DEFAULT);
    }
}
