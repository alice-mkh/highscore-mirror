// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.MobileScreenDetector : Object {
    public enum State {
        NONE,
        PORTRAIT,
        LANDSCAPE,
    }

    private const int MOBILE_SIZE_THRESHOLD = 400;

    public weak Gtk.Window window { get; construct; }

    public State state { get; private set; }

    private Gdk.Monitor? current_monitor;

    public MobileScreenDetector (Gtk.Window window) {
        Object (window: window);
    }

    construct {
        window.show.connect (() => {
            var surface = window.get_native ().get_surface ();

            check_monitor_changed ();

            surface.enter_monitor.connect (check_monitor_changed);
            surface.leave_monitor.connect (check_monitor_changed);
        });

        window.hide.connect (() => {
            var surface = window.get_native ().get_surface ();

            surface.enter_monitor.disconnect (check_monitor_changed);
            surface.leave_monitor.disconnect (check_monitor_changed);
        });

        check_monitor_changed ();
    }

    private void check_monitor_changed () {
        var surface = window.get_surface ();
        if (surface == null)
            return;

        var monitor = window.get_display ().get_monitor_at_surface (surface);

        if (monitor == current_monitor)
            return;

        if (current_monitor != null)
            monitor.notify["geometry"].disconnect (check_monitor_geometry);

        current_monitor = monitor;

        if (current_monitor != null) {
            monitor.notify["geometry"].connect (check_monitor_geometry);

            check_monitor_geometry ();
        }
    }

    private void check_monitor_geometry () {
        if (!window.maximized) {
            state = NONE;
            return;
        }

        var g = current_monitor.geometry;

        if (g.height <= MOBILE_SIZE_THRESHOLD && g.width > MOBILE_SIZE_THRESHOLD)
            state = LANDSCAPE;
        else if (g.width <= MOBILE_SIZE_THRESHOLD && g.height > MOBILE_SIZE_THRESHOLD)
            state = PORTRAIT;
        else
            state = NONE;
    }
}
