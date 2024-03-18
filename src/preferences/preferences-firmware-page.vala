// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.PreferencesFirmwareRow : Adw.ActionRow {
    public Firmware firmware { get; construct; }
    public bool installed { get; set; }

    private Gtk.Image status;

    public PreferencesFirmwareRow (Firmware firmware) {
        Object (firmware: firmware);
    }

    construct {
        title = firmware.name;
        subtitle = firmware.filename;

        status = new Gtk.Image ();
        add_suffix (status);

        update_status ();

        notify["installed"].connect (update_status);
    }

    private void update_status () {
        if (installed) {
            status.icon_name = "firmware-installed-symbolic";
            status.add_css_class ("success");
            status.remove_css_class ("error");
            tooltip_text = _("Installed");
        } else {
            status.icon_name = "firmware-missing-symbolic";
            status.add_css_class ("error");
            status.remove_css_class ("success");
            tooltip_text = _("Missing");
        }
    }
}

public class Highscore.PreferencesFirmwarePage : Adw.PreferencesPage {
    private HashTable<Firmware, PreferencesFirmwareRow> rows;
    private Firmware[] all_firmware;

    private Adw.PreferencesGroup install_group;

    construct {
        name = "firmware";
        title = _("Firmware");
        icon_name = "preferences-firmware-symbolic";
    }

    static construct {
        install_action ("firmware.install", null, widget => {
            var self = widget as PreferencesFirmwarePage;

            self.install_firmware.begin ();
        });
    }

    public override void map () {
        base.map ();

        if (all_firmware != null)
            return;

        all_firmware = {};
        rows = new HashTable<Firmware, PreferencesFirmwareRow> (direct_hash, direct_equal);

        var platforms = PlatformRegister.get_register ().get_all_platforms ();
        foreach (var platform in platforms) {
            var list = FirmwareList.create (platform);
            var firmware = list.get_firmware ();

            if (firmware.length == 0)
                continue;

            var group = new Adw.PreferencesGroup () {
                title = platform.name,
            };

            foreach (var f in firmware) {
                var row = new PreferencesFirmwareRow (f);
                rows[f] = row;
                group.add (row);

                try {
                    f.check ();
                    row.installed = true;
                } catch (Error e) {
                }

                all_firmware += f;
            }

            add (group);
        }

        install_group = new Adw.PreferencesGroup ();

        var btn = new Gtk.Button () {
            label = _("_Install Firmware…"),
            use_underline = true,
            can_shrink = true,
            halign = CENTER,
            action_name = "firmware.install",
            visible = !check_complete (),
        };

        btn.add_css_class ("suggested-action");
        btn.add_css_class ("pill");

        install_group.add (btn);

        add (install_group);
    }

    private bool check_complete () {
        foreach (var f in all_firmware) {
            if (!rows[f].installed)
                return false;
        }

        return true;
    }

    private void show_toast (Adw.Toast toast) {
        var dialog = get_ancestor (typeof (Adw.PreferencesDialog) )as Adw.PreferencesDialog;

        assert (dialog != null);

        dialog.add_toast (toast);
    }

    private async void install_firmware () {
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

        Bytes bytes;

        try {
            bytes = yield file.load_bytes_async (null, null);
        } catch (Error e) {
            show_toast (new Adw.Toast (e.message));
            return;
        }

        var md5 = Checksum.compute_for_bytes (MD5, bytes);
        var sha512 = Checksum.compute_for_bytes (SHA512, bytes);

        foreach (var f in all_firmware) {
            if (md5 != f.md5)
                continue;

            if (sha512 != f.sha512)
                continue;

            if (rows[f].installed) {
                show_toast (new Adw.Toast (_("Already installed")));
                return;
            }

            var dest = f.get_file ();

            try {
                yield file.copy_async (dest, TARGET_DEFAULT_PERMS);
            } catch (Error e) {
                show_toast (new Adw.Toast (e.message));
                return;
            }

            rows[f].installed = true;

            install_group.visible = !check_complete ();

            return;
        }

        show_toast (new Adw.Toast (_("Not a firmware")));
    }
}
