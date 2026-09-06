// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/general/preferences-general-page.ui")]
internal class Highscore.PreferencesGeneralPage : Adw.NavigationPage {
    [GtkChild]
    private unowned Adw.ComboRow region_row;

    public string library_dir { get; set; }
    public bool show_empty_platforms { get; set; }
    public bool always_dark { get; set; }

    public double audio_volume { get; set; }
    public bool audio_mute { get; set; }

    public bool pause_when_inactive { get; set; }
    public bool load_state_on_startup { get; set; }
    public bool autosave { get; set; }
    public string region { get; set; }

    public bool region_changed { get; set; }

    private Settings settings;

    [GtkChild]
    private unowned Adw.ActionRow library_row;

    construct {
        settings = new Settings ("app.drey.Highscore");

        settings.bind ("library-dir", this, "library-dir", DEFAULT);
        settings.bind ("show-empty-platforms", this, "show-empty-platforms", DEFAULT);
        settings.bind ("always-dark", this, "always-dark", DEFAULT);

        settings.bind ("audio-volume", this, "audio-volume", DEFAULT);
        settings.bind ("audio-mute", this, "audio-mute", DEFAULT);

        settings.bind ("pause-when-inactive", this, "pause-when-inactive", DEFAULT);
        settings.bind ("load-state-on-startup", this, "load-state-on-startup", DEFAULT);
        settings.bind ("autosave", this, "autosave", DEFAULT);
        settings.bind ("region", this, "region", DEFAULT);

        update_library_row ();
        update_region_row ();

        notify["region"].connect (update_region_row);
    }

    static construct {
        install_action ("preferences.select-library-folder", null, widget => {
            var self = widget as PreferencesGeneralPage;

            self.select_library_folder.begin ();
        });

        typeof (VolumeRow).ensure ();
    }

    private async void select_library_folder () {
        var dialog = new Gtk.FileDialog () {
            title = _("Select Library Folder"),
            modal = true,
        };

        File folder = null;

        try {
            folder = yield dialog.select_folder (get_root () as Gtk.Window, null);
        } catch (Gtk.DialogError e) {
            return;
        } catch (Error e) {
            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Failed to select library folder: %s"), e.message
            ));
            return;
        }

        settings.set_string ("library-dir", folder.get_path ());

        update_library_row ();
    }

    private void update_library_row () {
        var file = File.new_for_path (library_dir);

        try {
            file = FileUtils.try_get_host_file (file);
        } catch (Error e) {
            warning ("Failed to get host file: %s", e.message);
        }

        library_row.set_subtitle (file.peek_path ());
    }

    [GtkCallback]
    private string get_region_name (Gtk.EnumListItem? item) {
        if (item == null) {
            var region = RegionUtils.get_auto ();

            return _("Auto (%s)".printf (region.get_display_name ()));
        }

        var region = (Region) item.value;

        return region.get_display_name ();
    }

    [GtkCallback]
    private string get_region_str (Gtk.EnumListItem? item) {
        if (item == null)
            return "auto";

        var region = (Region) item.value;

        return region.to_string ();
    }

    private void update_region_row () {
        var r = Region.from_string (region);

        if (r == null)
            region_row.selected = 0;
        else
            region_row.selected = 1 + r;

        var current_region = RegionUtils.get_current ();
        var new_region = RegionUtils.determine_current ();

        region_changed = current_region != new_region;
    }
}
