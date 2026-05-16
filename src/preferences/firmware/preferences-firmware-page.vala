// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/firmware/preferences-firmware-page.ui")]
public class Highscore.PreferencesFirmwarePage : Adw.NavigationPage {
    [GtkChild]
    private unowned Adw.PreferencesPage contents;

    private HashTable<Firmware, FirmwareRow> rows;
    private Settings settings;

    construct {
        rows = new HashTable<Firmware, FirmwareRow> (direct_hash, direct_equal);
        settings = new Settings ("app.drey.Highscore");

        settings.changed["region"].connect (reload);

        reload ();
    }

    static construct {
        install_action ("firmware.install", null, widget => {
            var self = widget as PreferencesFirmwarePage;

            self.open_and_install_firmware.begin ();
        });

        typeof (DropOverlay).ensure ();
    }

    private void clear () {
        while (contents.get_group (0) != null)
            contents.remove (contents.get_group (0));

        rows.remove_all ();
    }

    private void reload () {
        clear ();

        var region = RegionUtils.get_current ();

        var manager = FirmwareManager.get_instance ();
        var platforms = PlatformRegister.get_instance ().get_all_platforms (
            region, INCLUDE_ADAPTERS
        );

        foreach (var platform in platforms) {
            var list = manager.list_firmware_for_platform (platform, true);
            if (list == null)
                continue;

            var group = new Adw.PreferencesGroup () {
                title = platform.get_name (region)
            };

            foreach (var f in list.list_firmware ()) {
                var row = new FirmwareRow (f);
                rows[f] = row;
                group.add (row);

                try {
                    f.check ();
                    row.installed = true;
                } catch (Error e) {
                }
            }

            contents.add (group);
        }
    }

    private async void open_and_install_firmware () {
        var root = get_root () as Gtk.Window;
        var dialog = new Gtk.FileDialog ();
        ListModel? files = null;

        dialog.title = _("Select Firmware");

        try {
            files = yield dialog.open_multiple (root, null);
        } catch (Gtk.DialogError e) {
            return;
        } catch (Error e) {
            WidgetUtils.show_toast (this, new Adw.Toast (e.message));
            return;
        }

        if (files == null)
            return;

        for (uint i = 0; i < files.get_n_items (); i++)
            yield install_file (files.get_item (i) as File);
    }

    private async void install_file (File file) {
        var manager = FirmwareManager.get_instance ();

        try {
            bool reinstalled = yield manager.install_firmware (file);

            if (reinstalled) {
                WidgetUtils.show_toast (
                    this, new Adw.Toast (_("Replaced existing firmware")
                ));
            }
        } catch (Error e) {
            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Error installing: %s"), e.message
            ));
        }
    }

    private async void install_files (Gdk.FileList list) {
        foreach (var file in list.get_files ())
            yield install_file (file);
    }

    [GtkCallback]
    private bool firmware_drop_cb (Gdk.FileList list) {
        install_files.begin (list);

        return true;
    }
}
