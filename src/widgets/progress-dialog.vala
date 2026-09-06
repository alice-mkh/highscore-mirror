// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/widgets/progress-dialog.ui")]
internal class Highscore.ProgressDialog : Adw.AlertDialog {
    public Cancellable cancellable { get; construct; }
    public double progress { get; set; }

    private bool closing;

    [GtkChild]
    private unowned Gtk.Label status_label;

    public ProgressDialog (Cancellable cancellable, string label) {
        Object (cancellable: cancellable, heading: label);
    }

    construct {
        notify["progress"].connect (update_progress);

        cancellable.cancelled.connect (() => {
            if (closing)
                return;

            close ();
            closing = true;
        });

        update_progress ();

        can_close = true;
        closed.connect (() => {
            if (closing)
                return;

            cancellable.cancel ();
            closing = true;
        });
    }

    private void update_progress () {
        double p = progress.clamp (0, 1);

        status_label.label = _("%.01lf%% complete").printf (p * 100);
    }

    public void finish () {
        closing = true;
        close ();
    }
}
