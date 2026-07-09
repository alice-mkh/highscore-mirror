// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/platforms/playstation/playstation-properties.ui")]
public class Highscore.PlayStation.Properties : PlatformProperties {
    public AnalogMode analog_mode { get; set; }

    [GtkChild]
    private unowned Adw.PreferencesGroup controller_group;
    [GtkChild]
    private unowned Adw.ComboRow analog_mode_row;
    [GtkChild]
    private unowned Adw.EnumListModel analog_mode_model;

    private Settings settings;

    public Properties (Game game) {
        Object (game: game);
    }

    construct {
        settings = new GameSettings (game).get_platform (PLAYSTATION);

        var metadata = game.metadata as Metadata;
        var controller_flags = Overrides.get_controllers (metadata.disc_id);
        bool is_digital = DIGITAL in controller_flags;
        bool is_analog = ANALOG in controller_flags;
        bool is_dualshock = DUALSHOCK in controller_flags;

        if (is_digital && (is_dualshock || is_analog)) {
            visible = true;

            AnalogMode.bind_settings (settings, "analog-mode", this, "analog-mode", DEFAULT);
            notify["analog-mode"].connect (update);
            update ();
        }

        var register = PlatformRegister.get_instance ();

        controller_group.title = register.get_platform (PLAYSTATION).name;
    }

    private void update () {
        analog_mode_row.selected = analog_mode_model.find_position ((int) analog_mode);
    }

    [GtkCallback]
    private string get_analog_mode_name (AnalogMode type) {
        return type.get_display_name ();
    }
}
