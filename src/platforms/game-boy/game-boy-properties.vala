// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/platforms/game-boy/game-boy-properties.ui")]
public class Highscore.GameBoy.Properties : PlatformProperties {
    [GtkChild]
    private unowned Adw.PreferencesGroup model_group;
    [GtkChild]
    private unowned Adw.ComboRow model_row;
    [GtkChild]
    private unowned Adw.PreferencesGroup sgb_group;

    private Settings settings;

    public Hs.GameBoyModel model { get; set; }
    public bool sgb_border { get; set; }

    construct {
        settings = new GameSettings (game).get_platform ();

        if (settings.get_user_value ("model") == null) {
            var model = Model.get_auto_for_game (game);
            settings.set_string ("model", Model.to_string (model));
        }

        setup_models ();

        settings.bind ("model", this, "model", DEFAULT);
        settings.bind ("sgb-border", this, "sgb-border", DEFAULT);
    }

    static construct {
        install_property_action ("gb.model", "model");
    }

    protected override void map () {
        base.map ();
    }

    private void setup_models () {
        var metadata = game.metadata as Metadata;
        var models = metadata.get_supported_models ();

        if (models.length > 1) {
            var models_model = new Gtk.StringList (null);
            foreach (var model in models)
                models_model.append (Model.to_display_name (model));

            model_row.model = models_model;

            bind_property (
                "model", model_row, "selected", SYNC_CREATE | BIDIRECTIONAL,
                (binding, from_value, ref to_value) => {
                    var model = (Hs.GameBoyModel) from_value.get_enum ();

                    int index = -1;

                    for (int i = 0; i < models.length; i++) {
                        if (models[i] == model)
                            index = i;
                    }

                    to_value = index < 0 ? Gtk.INVALID_LIST_POSITION : (uint) index;
                    return true;
                },
                (binding, from_value, ref to_value) => {
                    uint selected = from_value.get_uint ();

                    if (selected == Gtk.INVALID_LIST_POSITION)
                        return false;

                    var model = models[selected];

                    to_value = model;
                    return true;
                }
            );

            notify["model"].connect (update_sensitivity);

            update_sensitivity ();
        } else {
            model_group.visible = false;
        }

        foreach (var m in models) {
            if (m == SUPER_GAME_BOY || m == SUPER_GAME_BOY_2)
                sgb_group.visible = true;
        }

        visible = model_group.visible || sgb_group.visible;
    }

    private void update_sensitivity () {
        sgb_group.sensitive = (model == SUPER_GAME_BOY || model == SUPER_GAME_BOY_2);
    }
}
