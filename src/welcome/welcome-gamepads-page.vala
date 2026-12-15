// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.WelcomeGamepadDialog : Adw.Dialog {
    public Gamepad gamepad { get; construct; }

    public WelcomeGamepadDialog (Gamepad gamepad) {
        Object (gamepad: gamepad);
    }

    construct {
        content_width = 640;

        // This page will have subpages, so create a navigation view
        var nav_view = new Adw.NavigationView ();
        var page = new PreferencesGamepadPage (gamepad);

        nav_view.push (page);

        child = nav_view;
    }
}

[GtkTemplate (ui = "/app/drey/Highscore/welcome/welcome-gamepads-page.ui")]
public class Highscore.WelcomeGamepadsPage : WelcomePage {
    public unowned bool has_gamepads { get; set; }

    [GtkChild]
    private unowned Adw.StatusPage status_page;
    [GtkChild]
    private unowned Gtk.ListBox gamepads_list;

    private ListModel gamepads;

    construct {
        // FIXME: Stop using status page here
        var swindow = status_page.get_first_child () as Gtk.ScrolledWindow;
        swindow.vadjustment.value_changed.connect (adjustment_changed_cb);

        gamepads = GamepadManager.get_instance ().gamepads;

        gamepads_list.bind_model (gamepads, gamepads_bind_cb);

        gamepads.items_changed.connect (items_changed_cb);

        items_changed_cb ();
    }

    private void adjustment_changed_cb () {
        var swindow = status_page.get_first_child () as Gtk.ScrolledWindow;
        var value = swindow.vadjustment.value;

        block_prev = (value > 0);
    }

    private Gtk.Widget gamepads_bind_cb (Object item) {
        var gamepad = item as Gamepad;

        var row = new GamepadRow (gamepad);

        row.activated.connect (row_activated_cb);

        return row;
    }

    private void row_activated_cb (Adw.ActionRow row) {
        var gamepad_row = row as GamepadRow;
        var dialog = new WelcomeGamepadDialog (gamepad_row.gamepad);

        dialog.present (this);
    }

    private void items_changed_cb () {
        if (gamepads.get_n_items () > 0)
            has_gamepads = true;
    }
}
