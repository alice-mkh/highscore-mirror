// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.FirmwareRow : Adw.ActionRow {
    public Firmware firmware { get; construct; }
    public bool installed { get; set; }

    private Gtk.Label status;

    public FirmwareRow (Firmware firmware) {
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

