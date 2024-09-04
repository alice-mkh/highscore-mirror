// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/platforms/game-boy/game-boy-properties.ui")]
public class Highscore.GameBoy.Properties : PlatformProperties {
    [GtkChild]
    private unowned Adw.PreferencesGroup model_group;
    [GtkChild]
    private unowned Adw.PreferencesGroup gb_group;
    [GtkChild]
    private unowned Adw.PreferencesGroup gbc_group;
    [GtkChild]
    private unowned Adw.PreferencesGroup sgb_group;

    private Settings settings;

    public Hs.GameBoyModel model { get; set; }
    public bool correct_gbc_colors { get; set; }
    public bool sgb_border { get; set; }

    construct {
        settings = new GameSettings (game).get_platform ();

        if (settings.get_user_value ("model") == null) {
            var model = Model.get_auto_for_game (game);
            settings.set_string ("model", Model.to_string (model));
        }

        setup_model_group ();

        settings.bind ("model", this, "model", DEFAULT);
        settings.bind ("correct-gbc-colors", this, "correct-gbc-colors", DEFAULT);
        settings.bind ("sgb-border", this, "sgb-border", DEFAULT);
    }

    static construct {
        install_property_action ("gb.model", "model");
        install_action ("gb.palette", null, widget => {
            var self = widget as Properties;

            self.dialog.push_page (new PaletteList (self.game));
        });
    }

    protected override void map () {
        base.map ();
    }

    private void setup_model_group () {
        var metadata = game.metadata as Metadata;
        var models = metadata.get_supported_models ();

        if (models.length > 1) {
            foreach (var m in models) {
                var radio = new Gtk.CheckButton () {
                    valign = CENTER,
                    action_name = "gb.model",
                    action_target = new Variant.string (Model.to_string (m)),
                };

                var row = new Adw.ActionRow () {
                    title = Model.to_display_name (m),
                    activatable_widget = radio,
                };

                row.add_prefix (radio);

                model_group.add (row);
            }

            notify["model"].connect (update_sensitivity);

            update_sensitivity ();
        } else {
            model_group.visible = false;
        }

        foreach (var m in models) {
            if (m == GAME_BOY || m == GAME_BOY_POCKET)
                gb_group.visible = true;

            if (m == GAME_BOY_COLOR || m == GAME_BOY_ADVANCE)
                gbc_group.visible = true;

            if (m == SUPER_GAME_BOY || m == SUPER_GAME_BOY_2)
                sgb_group.visible = true;
        }

        visible = model_group.visible || gb_group.visible || gbc_group.visible || sgb_group.visible;
    }

    private void update_sensitivity () {
        gb_group.sensitive = (model == GAME_BOY || model == GAME_BOY_POCKET);
        gbc_group.sensitive = (model == GAME_BOY_COLOR || model == GAME_BOY_ADVANCE);
        sgb_group.sensitive = (model == SUPER_GAME_BOY || model == SUPER_GAME_BOY_2);
    }
}
