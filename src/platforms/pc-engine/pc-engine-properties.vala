// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/platforms/pc-engine/pc-engine-properties.ui")]
public class Highscore.PcEngine.Properties : PlatformProperties {
    [GtkChild]
    private unowned Adw.PreferencesGroup group;

    private Settings settings;

    public bool six_button_controller { get; set; }
    public bool use_sgx { get; set; }

    public bool can_toggle_sgx { get; private set; }

    public Properties (Game game) {
        Object (game: game);
    }

    construct {
        settings = new GameSettings (game).get_platform (PC_ENGINE);

        settings.bind ("six-button-controller", this, "six-button-controller", DEFAULT);

        var support = Databases.get_supergrafx_support (game);
        can_toggle_sgx = support == OPTIONAL;

        if (can_toggle_sgx)
            settings.bind ("use-sgx", this, "use-sgx", DEFAULT);

        var register = PlatformRegister.get_instance ();

        group.title = register.get_platform (PC_ENGINE).name;
    }
}
