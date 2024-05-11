// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.PreferencesGamepadRow : Adw.ActionRow {
    public Gamepad gamepad { get; construct; }

    public PreferencesGamepadRow (Gamepad gamepad) {
        Object (gamepad: gamepad);
    }

    construct {
        activatable = true;

        gamepad.bind_property ("name", this, "title", SYNC_CREATE);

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

    construct {
        var manager = GamepadManager.get_instance ();

        foreach (var gamepad in manager.get_connected_gamepads ())
            add_gamepad (gamepad);

        manager.gamepad_added.connect (add_gamepad);
        manager.gamepad_removed.connect (remove_gamepad);
    }

    private void add_gamepad (Gamepad gamepad) {
        var row = new PreferencesGamepadRow (gamepad);

        row.activated.connect (() => {
            push_subpage (new PreferencesGamepadPage (gamepad));
        });

        gamepads_list.append (row);

        gamepads_group.visible = true;
        no_gamepads_group.visible = false;
    }

    private void remove_gamepad (Gamepad gamepad) {
        PreferencesGamepadRow row_to_remove = null;
        int i = 0;

        while (true) {
            var row = gamepads_list.get_row_at_index (i++);

            if (row == null)
                return;

            assert (row is PreferencesGamepadRow);

            var gamepad_row = row as PreferencesGamepadRow;

            if (gamepad_row.gamepad == gamepad) {
                row_to_remove = gamepad_row;
                break;
            }
        }

        if (row_to_remove == null)
            return;

        gamepads_list.remove (row_to_remove);

        gamepads_group.visible = gamepads_list.get_row_at_index (0) != null;
        no_gamepads_group.visible = !gamepads_group.visible;
    }
}
