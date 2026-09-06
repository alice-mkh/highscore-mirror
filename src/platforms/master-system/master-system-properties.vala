// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/platforms/master-system/master-system-properties.ui")]
internal class Highscore.MasterSystem.Properties : PlatformProperties {
    [GtkChild]
    private unowned Adw.PreferencesGroup group;

    private Settings settings;

    public bool fm_audio { get; set; }

    public Properties (Game game) {
        Object (game: game);
    }

    construct {
        settings = game.get_settings ().get_platform (MASTER_SYSTEM);

        settings.bind ("fm-audio", this, "fm-audio", DEFAULT);

        var registry = PlatformRegistry.get_instance ();

        group.title = registry.get_platform (MASTER_SYSTEM).name;
    }
}
