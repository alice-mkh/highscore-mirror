// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.Fds.RunnerDelegate : Nes.RunnerDelegate {
    public RunnerDelegate (Runner runner) {
        Object (runner: runner);
    }

    public override Gtk.Widget? create_header_widget (FullscreenView view) {
        var n_sides = runner.media_length;
        if (n_sides < 2)
            return null;

        string[] sides = {};
        for (uint i = 0; i < n_sides; i++)
            sides += _("Side %c").printf ('A' + (int) i);

        var switcher = new MediaSwitcher (FLOPPY, _("Switch Disk Side"), sides);

        switcher.track_fullscreen (view);

        runner.bind_property (
            "current-media", switcher, "selected-media", SYNC_CREATE | BIDIRECTIONAL
        );

        return switcher;
    }

    public override OverlayMenuAddin? create_overlay_menu () {
        var n_sides = runner.media_length;
        if (n_sides < 2)
            return null;

        string[] sides = {};
        for (uint i = 0; i < n_sides; i++)
            sides += _("Side %c").printf ('A' + (int) i);

        var switcher = new OverlayMenuMediaSwitcher ("fds", _("Switch Disk Side"), sides);

        runner.bind_property (
            "current-media", switcher, "selected-media", SYNC_CREATE | BIDIRECTIONAL
        );

        return switcher;
    }
}
