// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/input/preferences-input-page.ui")]
public class Highscore.PreferencesInputPage : PreferencesPage {
    [GtkChild]
    private unowned Adw.PreferencesGroup gamepads_group;
    [GtkChild]
    private unowned Adw.PreferencesGroup no_gamepads_group;
    [GtkChild]
    private unowned Adw.PreferencesGroup devices_group;
    [GtkChild]
    private unowned Adw.NavigationView nav_view;

    public bool touch_controls { get; set; }
    public bool touch_feedback { get; set; }

    public bool touch_feedback_available {
        get {
            return Lfb.is_initted ();
        }
    }

    private Settings settings;

    construct {
        settings = new Settings ("app.drey.Highscore");

        settings.bind ("touch-controls", this, "touch-controls", DEFAULT);
        settings.bind ("touch-feedback", this, "touch-feedback", DEFAULT);

        var gamepads = GamepadManager.get_instance ().gamepads;

        gamepads_group.bind_model (gamepads, item => {
            var gamepad = item as Gamepad;

            var row = new GamepadRow (gamepad) {
                show_status = true,
            };

            row.activated.connect (() => {
                var page = new PreferencesGamepadPage (gamepad);

                page.push_page.connect (nav_view.push);

                nav_view.push (page);
            });

            return row;
        });

        gamepads.items_changed.connect (() => {
            gamepads_group.visible = gamepads.n_items > 0;
            no_gamepads_group.visible = gamepads.n_items == 0;
        });

        gamepads_group.visible = gamepads.n_items > 0;
        no_gamepads_group.visible = gamepads.n_items == 0;

        for (uint i = 0; i < InputDeviceManager.N_PLAYERS; i++)
            devices_group.add (new InputDeviceRow (i));
    }

    public override void reset () {
        nav_view.pop_to_tag ("root");
    }
}
