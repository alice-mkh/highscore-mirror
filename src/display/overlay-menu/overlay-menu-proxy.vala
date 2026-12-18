// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.OverlayMenuProxy : Adw.Bin {
    public unowned OverlayMenu menu { get; set; }

    private GamepadController controller;
    private Settings settings;

    construct {
        focusable = true;

        settings = new Settings ("app.drey.Highscore");

        controller = new GamepadController (this);

        settings.bind (
            "pause-when-inactive", controller, "enabled", GET
        );

        controller.home.connect (resume_cb);
        controller.navigate.connect (menu.navigate);
        controller.select.connect (menu.select);
        controller.cancel.connect (menu.cancel);
        controller.left_page.connect (menu.left_page);
        controller.right_page.connect (menu.right_page);

        var shortcut_controller = new Gtk.ShortcutController ();

        add_arrow_shortcut (shortcut_controller, Gdk.Key.Up,    Gdk.Key.KP_Up,    UP);
        add_arrow_shortcut (shortcut_controller, Gdk.Key.Down,  Gdk.Key.KP_Down,  DOWN);
        add_arrow_shortcut (shortcut_controller, Gdk.Key.Left,  Gdk.Key.KP_Left,  LEFT);
        add_arrow_shortcut (shortcut_controller, Gdk.Key.Right, Gdk.Key.KP_Right, RIGHT);

        add_activate_shortcut (shortcut_controller, Gdk.Key.space);
        add_activate_shortcut (shortcut_controller, Gdk.Key.KP_Space);
        add_activate_shortcut (shortcut_controller, Gdk.Key.Return);
        add_activate_shortcut (shortcut_controller, Gdk.Key.ISO_Enter);
        add_activate_shortcut (shortcut_controller, Gdk.Key.KP_Enter);

        shortcut_controller.add_shortcut (new Gtk.Shortcut (
            new Gtk.KeyvalTrigger (Gdk.Key.Escape, 0),
            new Gtk.CallbackAction (cancel_shortcut_cb)
        ));

        add_controller (shortcut_controller);
    }

    private void resume_cb () {
        menu.resume ();
    }

    static construct {
        set_css_name ("overlay-menu");
    }

    private inline void add_arrow_shortcut (
        Gtk.ShortcutController controller,
        uint keyval1,
        uint keyval2,
        InputDirection dir
    ) {
        controller.add_shortcut (new Gtk.Shortcut.with_arguments (
            new Gtk.AlternativeTrigger (
                new Gtk.KeyvalTrigger (keyval1, 0),
                new Gtk.KeyvalTrigger (keyval2, 0)
            ),
            new Gtk.CallbackAction (navigate_shortcut_cb),
            "i", dir
        ));
    }

    private inline void add_activate_shortcut (Gtk.ShortcutController controller, uint keyval) {
        controller.add_shortcut (new Gtk.Shortcut (
            new Gtk.KeyvalTrigger (keyval, 0),
            new Gtk.CallbackAction (select_shortcut_cb)
        ));
    }

    private bool navigate_shortcut_cb (Gtk.Widget widget, Variant? args) {
        var dir = args.get_int32 ();

        menu.navigate (dir);

        return Gdk.EVENT_STOP;
    }

    private bool cancel_shortcut_cb () {
        menu.cancel ();

        return Gdk.EVENT_STOP;
    }

    private bool select_shortcut_cb () {
        menu.select ();

        return Gdk.EVENT_STOP;
    }
}
