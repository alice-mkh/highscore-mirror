// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.PreferencesFirmwareRow : Adw.ActionRow {
    public Firmware firmware { get; construct; }
    public bool installed { get; set; }

    private Gtk.Label status;

    public PreferencesFirmwareRow (Firmware firmware) {
        Object (firmware: firmware);
    }

    construct {
        title = firmware.name;

        status = new Gtk.Label (null) {
            ellipsize = END,
        };
        add_suffix (status);

        update_status ();

        firmware.changed.connect (check);
        notify["installed"].connect (update_status);
    }

    private void update_status () {
        if (installed) {
            status.label = _("Installed");
            status.add_css_class ("dimmed");
            status.remove_css_class ("error");
        } else {
            status.label = _("Missing");
            status.add_css_class ("error");
            status.remove_css_class ("dimmed");
        }
    }

    private void check () {
        try {
            firmware.check ();
            installed = true;
        } catch (Error e) {
        }
    }
}

[GtkTemplate (ui = "/app/drey/Highscore/preferences/preferences-firmware-page.ui")]
public class Highscore.PreferencesFirmwarePage : PreferencesPage {
    [GtkChild]
    private unowned Adw.PreferencesPage contents;

    public bool firmware_installed { get; private set; }

    private HashTable<Firmware, PreferencesFirmwareRow> rows;

    construct {
        rows = new HashTable<Firmware, PreferencesFirmwareRow> (direct_hash, direct_equal);

        var manager = FirmwareManager.get_instance ();
        var platforms = PlatformRegister.get_register ().get_all_platforms (
            INCLUDE_ADAPTERS
        );

        foreach (var platform in platforms) {
            if (platform.guest != null)
                continue;

            var list = manager.list_firmware_for_platform_and_adapters (platform);
            if (list.length == 0)
                continue;

            var group = new Adw.PreferencesGroup () {
                title = platform.name,
            };

            foreach (var f in list) {
                var row = new PreferencesFirmwareRow (f);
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

    static construct {
        install_action ("firmware.install", null, widget => {
            var self = widget as PreferencesFirmwarePage;

            self.open_and_install_firmware.begin ();
        });
    }

    private async void open_and_install_firmware () {
        var root = get_root () as Gtk.Window;
        var dialog = new Gtk.FileDialog ();
        File? file = null;

        dialog.title = _("Select Firmware");

        try {
            file = yield dialog.open (root, null);
        } catch (Gtk.DialogError e) {
            return;
        } catch (Error e) {
            show_toast (new Adw.Toast (e.message));
            return;
        }

        if (file == null)
            return;

        yield install_file (file);
    }

    private async void install_file (File file) {
        var manager = FirmwareManager.get_instance ();

        try {
            bool reinstalled = yield manager.install_firmware (file);
            if (reinstalled)
                show_toast (new Adw.Toast (_("Replaced existing firmware")));
        } catch (Error e) {
            show_toast (new Adw.Toast.format (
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
