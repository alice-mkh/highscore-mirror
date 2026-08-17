// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/platforms/game-boy/game-boy-properties.ui")]
public class Highscore.GameBoy.Properties : PlatformProperties {
    [GtkChild]
    private unowned Adw.PreferencesGroup group;
    [GtkChild]
    private unowned Adw.ComboRow model_row;
    [GtkChild]
    private unowned Gtk.Label error_message;

    private Settings settings;

    public Hs.GameBoyModel model { get; set; }

    private Highscore.FirmwareList firmware_list;

    public Properties (Game game) {
        Object (game: game);
    }

    construct {
        settings = game.get_settings ().get_platform (GAME_BOY);

        if (settings.get_user_value ("model") == null) {
            var metadata = game.metadata as Metadata;
            var model = metadata.get_default_model ();
            settings.set_string ("model", Model.to_string (model));
        }

        setup_models ();

        settings.bind ("model", this, "model", DEFAULT);

        var registry = PlatformRegistry.get_instance ();
        var manager = FirmwareManager.get_instance ();

        var sgb_platform = registry.get_platform (SUPER_GAME_BOY);

        firmware_list = manager.list_firmware_for_platform (sgb_platform);
        firmware_list.changed.connect (update_error);

        update_error ();

        notify["model"].connect (() => {
            game.presentation_platform_changed ();
            update_error ();
        });

        group.title = registry.get_platform (GAME_BOY).name;
    }

    ~Properties () {
        firmware_list.changed.disconnect (update_error);
    }

    static construct {
        install_property_action ("gb.model", "model");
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
        } else {
            visible = false;
        }
    }

    private void update_error () {
        if (model != SUPER_GAME_BOY && model != SUPER_GAME_BOY_2) {
            error_message.visible = false;
            resize_dialog ();
            return;
        }

        Hs.SuperGameBoyFirmware id;

        if (model == SUPER_GAME_BOY_2)
            id = SGB2_ROM;
        else
            id = SGB_ROM;

        var firmware = firmware_list.get_firmware (id);

        try {
            firmware.check ();
            error_message.visible = false;
        } catch (Error e) {
            // Translators: the %s will be either "Super Game Boy ROM"
            // or "Super Game Boy 2 ROM" from super-game-boy-firmware-list.vala
            error_message.label = _("Requires %s").printf (firmware.name);
            error_message.visible = true;
        }

        resize_dialog ();
    }
}
