// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.PreferencesGamepadRow : Adw.ActionRow {
    public Gamepad gamepad { get; construct; }

    public PreferencesGamepadRow (Gamepad gamepad) {
        Object (gamepad: gamepad);
    }

    construct {
        activatable = true;

        gamepad.bind_property ("name", this, "title", SYNC_CREATE);
        gamepad.bind_property (
            "connected", this, "subtitle", SYNC_CREATE,
            (binding, from_value, ref to_value) => {
                if (from_value.get_boolean ())
                    to_value = _("Connected");
                else
                    to_value = "";

                return true;
            }
        );

        var image = new Gtk.Image () {
            icon_name = "go-next-symbolic",
        };

        add_suffix (image);
    }
}

[GtkTemplate (ui = "/org/gnome/World/Highscore2/preferences/preferences-input-page.ui")]
public class Highscore.PreferencesInputPage : PreferencesPage {
    [GtkChild]
    private unowned Adw.PreferencesGroup gamepads_group;
    [GtkChild]
    private unowned Gtk.ListBox gamepads_list;
    [GtkChild]
    private unowned Adw.PreferencesGroup no_gamepads_group;
    [GtkChild]
    private unowned Adw.PreferencesGroup controllers_group;

    construct {
        var gamepads = GamepadManager.get_instance ().gamepads;

        gamepads_list.bind_model (gamepads, item => {
            var gamepad = item as Gamepad;

            var row = new PreferencesGamepadRow (gamepad);

            row.activated.connect (() => {
                push_subpage (new PreferencesGamepadPage (gamepad));
            });

            return row;
        });

        gamepads.items_changed.connect (() => {
            gamepads_group.visible = gamepads.n_items > 0;
            no_gamepads_group.visible = gamepads.n_items == 0;
        });

        gamepads_group.visible = gamepads.n_items > 0;
        no_gamepads_group.visible = gamepads.n_items == 0;

        for (uint i = 0; i < ControllerManager.N_PLAYERS; i++)
            controllers_group.add (new PreferencesControllerRow (i));
    }
}
