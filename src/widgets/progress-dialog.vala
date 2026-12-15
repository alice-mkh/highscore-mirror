// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/widgets/progress-dialog.ui")]
public class Highscore.ProgressDialog : Adw.AlertDialog {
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

        update_progress ();

        cancellable.cancelled.connect (cancelled_cb);
    }

    private void update_progress () {
        double p = progress.clamp (0, 1);

        status_label.label = _("%.01lf%% complete").printf (p * 100);
    }

    [GtkCallback]
    private void closed_cb () {
        if (closing)
            return;

        cancellable.cancel ();
        closing = true;
    }

    private void cancelled_cb () {
        if (closing)
            return;

        close ();
        closing = true;
    }

    public void finish () {
        closing = true;
        close ();
    }
}
