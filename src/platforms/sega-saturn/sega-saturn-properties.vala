// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/platforms/sega-saturn/sega-saturn-properties.ui")]
public class Highscore.SegaSaturn.Properties : PlatformProperties {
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
        settings = new GameSettings (game).get_platform (SEGA_SATURN);

        var metadata = game.metadata as Metadata;
        bool supports_3d_pad = metadata.supports_3d_control_pad ();

        if (supports_3d_pad) {
            visible = true;

            AnalogMode.bind_settings (settings, "analog-mode", this, "analog-mode", DEFAULT);
            notify["analog-mode"].connect (update);
            update ();
        }

        var register = PlatformRegister.get_instance ();

        controller_group.title = register.get_platform (SEGA_SATURN).name;
    }

    private void update () {
        analog_mode_row.selected = analog_mode_model.find_position ((int) analog_mode);
    }

    [GtkCallback]
    private string get_analog_mode_name (AnalogMode type) {
        return type.get_display_name ();
    }
}
