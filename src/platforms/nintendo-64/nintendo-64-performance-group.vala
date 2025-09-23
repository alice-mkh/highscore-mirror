// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/platforms/nintendo-64/nintendo-64-performance-group.ui")]
public class Highscore.Nintendo64.PerformanceGroup : PlatformPerformanceGroup {
    [GtkChild]
    private unowned Adw.ComboRow emulation_mode_row;
    [GtkChild]
    private unowned Gtk.Label emulation_mode_label;

    public Hs.Nintendo64EmulationMode emulation_mode { get; set; }

    private Settings settings;

    public PerformanceGroup (Platform platform) {
        Object (platform: platform);
    }

    construct {
        settings = platform.get_settings ();

        EmulationMode.bind_settings (
            settings, "emulation-mode", this, "emulation-mode", DEFAULT
        );

        if (!Vulkan.get_lle_available ()) {
            emulation_mode = HLE;
            emulation_mode_row.sensitive = false;
            emulation_mode_label.label = _("Accurate mode is unavailable on this device");
        }
    }

    [GtkCallback]
    private string get_emulation_mode_name (Hs.Nintendo64EmulationMode type) {
        return EmulationMode.to_display_name (type);
    }
}
