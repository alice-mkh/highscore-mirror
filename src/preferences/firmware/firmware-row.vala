// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.FirmwareRow : Adw.ActionRow {
    public Firmware firmware { get; construct; }
    public Hs.Platform platform {get; construct; }
    public bool installed { get; set; }
    private bool required { get; private set; }

    private Gtk.Label status;

    public FirmwareRow (Firmware firmware, Hs.Platform platform) {
        Object (firmware: firmware, platform: platform);
    }

    construct {
        title = firmware.name;

        status = new Gtk.Label (null) {
            ellipsize = END,
        };
        add_suffix (status);

        bool unused = true;

        var cores = CoreRegistry.get_instance ().get_cores ();
        foreach (var core in cores) {
            var requirement = core.get_firmware_requirement (platform, firmware.id);

            if (requirement != UNUSED)
                unused = false;

            if (requirement == REQUIRED) {
                required = true;
                break;
            }
        }

        if (required)
            subtitle = _("Required");

        if (unused)
            sensitive = false;

        update_status ();

        firmware.changed.connect (check);
        notify["installed"].connect (update_status);
    }

    private void update_status () {
        status.label = installed ? _("Installed") : _("Missing");

        if (required && !installed) {
            status.add_css_class ("error");
            status.remove_css_class ("dimmed");
        } else {
            status.add_css_class ("dimmed");
            status.remove_css_class ("error");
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
