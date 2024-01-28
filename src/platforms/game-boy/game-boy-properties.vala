// This file is part of Highscore. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/World/Highscore2/platforms/game-boy/game-boy-properties.ui")]
public class Highscore.GameBoy.Properties : PlatformProperties {
    [GtkChild]
    private unowned Adw.PreferencesGroup model_group;
    [GtkChild]
    private unowned Adw.PreferencesGroup sgb_group;

    private Gtk.CheckButton[] model_buttons;
    private Settings settings;

    public Hs.GameBoyModel model { get; set; }
    public bool sgb_border { get; set; }

    construct {
        settings = new GameSettings (game).get_platform ();

        if (settings.get_user_value ("model") == null) {
            var model = Model.get_auto_for_game (game);
            settings.set_string ("model", Model.to_string (model));
        }

        setup_model_group ();

        notify["model"].connect (() => {
            sgb_group.visible = model == SUPER_GAME_BOY || model == SUPER_GAME_BOY_2;
        });

        settings.bind ("model", this, "model", DEFAULT);
        settings.bind ("sgb-border", this, "sgb-border", DEFAULT);
    }

    static construct {
        install_property_action ("gb.model", "model");
    }

    private void setup_model_group () {
        var metadata = game.metadata as Metadata;
        var models = metadata.get_supported_models ();

        Gtk.CheckButton first_button = null;

        model_buttons = new Gtk.CheckButton[Hs.GameBoyModel.SUPER_GAME_BOY_2 + 1];

        if (models.length > 1) {
            foreach (var m in models) {
                var radio = new Gtk.CheckButton () {
                    valign = CENTER,
                    action_name = "gb.model",
                    action_target = new Variant.string (Model.to_string (m)),
                };

                if (first_button == null)
                    first_button = radio;
                else
                    radio.group = first_button;

                var row = new Adw.ActionRow () {
                    title = Model.to_display_name (m),
                    activatable_widget = radio,
                };
                row.add_prefix (radio);

                model_group.add (row);

                model_buttons[m] = radio;
            }
        } else {
            model_group.visible = false;
        }
    }
}
