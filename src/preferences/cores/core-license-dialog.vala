// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/cores/core-license-dialog.ui")]
public class Highscore.CoreLicenseDialog : Adw.Dialog {
    [GtkChild]
    private unowned Gtk.TextBuffer text_buffer;

    public Hs.CoreDescriptor core { get; construct; }

    public CoreLicenseDialog (Hs.CoreDescriptor core) {
        Object (core: core);
    }

    construct {
        title = _("%s License").printf (core.name);

        var legal_builder = new StringBuilder ();

        if (core.copyright != null) {
            foreach (var copyright in core.copyright)
                legal_builder.append_printf ("%s\n", copyright.strip ());

            legal_builder.append_c ('\n');
        }

        if (core.license_text != null) {
            var license = core.license_text;

            legal_builder.append (license);
        }

        text_buffer.text = legal_builder.free_and_steal ();

        Gtk.TextIter iter;
        text_buffer.get_iter_at_offset (out iter, 0);
        text_buffer.place_cursor (iter);
    }
}
