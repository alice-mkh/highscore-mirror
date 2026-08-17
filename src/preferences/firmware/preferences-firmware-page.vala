// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/firmware/preferences-firmware-page.ui")]
public class Highscore.PreferencesFirmwarePage : Adw.NavigationPage {
    [GtkChild]
    private unowned Adw.PreferencesPage required_page;
    [GtkChild]
    private unowned Adw.PreferencesPage optional_page;

    construct {
        populate (required_page, true);
        populate (optional_page, false);
    }

    private void populate (Adw.PreferencesPage page, bool required) {
        var manager = FirmwareManager.get_instance ();
        var platforms = PlatformRegistry.get_instance ().get_all_platforms (
            INCLUDE_ADAPTERS
        );

        foreach (var platform in platforms) {
            var list = manager.list_firmware_for_platform (platform, true);
            if (list == null)
                continue;

            var group = new Adw.PreferencesGroup () {
                title = platform.name
            };

            bool has_firmware = false;

            foreach (var f in list.list_firmware ()) {
                var requirement = f.get_requirement (platform.platform);
                if ((requirement == REQUIRED) != required)
                    continue;

                var row = new FirmwareRow (f, platform.platform);
                group.add (row);

                has_firmware = true;

                try {
                    f.check ();
                    row.installed = true;
                } catch (Error e) {
                }
            }

            if (has_firmware)
                page.add (group);
        }
    }

    static construct {
        install_action ("firmware.install", null, widget => {
            var self = widget as PreferencesFirmwarePage;

            self.open_and_install_firmware.begin ();
        });

        typeof (DropOverlay).ensure ();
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
