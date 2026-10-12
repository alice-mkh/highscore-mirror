// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.GamepadRow : Adw.ActionRow {
    public Gamepad gamepad { get; construct; }
    public bool show_status { get; set; }

    public GamepadRow (Gamepad gamepad) {
        Object (gamepad: gamepad);
    }

    construct {
        activatable = true;

        gamepad.bind_property ("name", this, "title", SYNC_CREATE);

        gamepad.notify["connected"].connect (update_subtitle);
        notify["show-status"].connect (update_subtitle);

        update_subtitle ();

        var image = new Gtk.Image () {
            icon_name = "go-next-symbolic",
            accessible_role = PRESENTATION,
        };

        add_suffix (image);
    }

    ~GamepadRow () {
        gamepad.notify["connected"].disconnect (update_subtitle);
    }

    private void update_subtitle () {
        if (show_status && gamepad.connected)
            subtitle = _("Connected");
        else
            subtitle = "";
    }
}
