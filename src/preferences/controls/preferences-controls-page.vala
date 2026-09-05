// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/controls/preferences-controls-page.ui")]
public class Highscore.PreferencesControlsPage : Adw.NavigationPage {
    private const int N_BUILTIN_GROUPS = 1;

    public Game? game { get; construct; }

    public Controller controller { get; set; }

    public KeyboardBindings? keyboard_bindings { get; private set; }
    public GamepadBindings? gamepad_bindings { get; private set; }
    public Gamepad? gamepad { get; private set; }

    public string status_message { get; set; }

    public bool modified { get; private set; }

    [GtkChild]
    private unowned ControllerSelector controller_selector;
    [GtkChild]
    private unowned Adw.PreferencesPage contents;
    [GtkChild]
    private unowned Adw.ComboRow device_row;
    [GtkChild]
    private unowned Adw.PreferencesGroup layers_group;
    [GtkChild]
    private unowned ControlsDiagram diagram;

    private HashTable<string, Adw.PreferencesGroup> groups;
    private BindingRow[] rows;
    private LayerRow[] layer_rows;
    private ControlsConfig config;

    private BindingRow? current_row;
    private Settings settings;
    private Settings state_settings;
    private string? error_message;

    private LayerRow? current_layer;

    public PreferencesControlsPage (Game? game) {
        Object (game: game);
    }

    construct {
        settings = new Settings ("app.drey.Highscore");
        state_settings = new Settings ("app.drey.Highscore.state");

        if (game != null) {
            var controller_id = get_controller_from_runner ();

            if (controller_id == null)
                controller_id = game.platform.get_effective_controller (game);

            if (controller_id != null)
                controller_selector.try_select_controller (controller_id);
        } else {
            if (likely (state_settings.get_user_value ("last-controller") != null)) {
                var last_controller = state_settings.get_string ("last-controller");

                controller_selector.try_select_controller (last_controller);
            }
        }

        if (likely (state_settings.get_user_value ("last-input-device") != null)) {
            var last_input_device = state_settings.get_string ("last-input-device");
            var model = device_row.model as ControlsDevicesModel;
            uint position = model.find (last_input_device);

            if (position != Gtk.INVALID_LIST_POSITION)
                device_row.selected = position;
        }

        groups = new HashTable<string, Adw.PreferencesGroup> (str_hash, str_equal);
        rows = {};

        update_controller ();

        notify["controller"].connect (update_controller);

        var child = contents.get_first_child ().get_first_child ();

        if (likely (child is Gtk.Viewport)) {
            var viewport = child as Gtk.Viewport;
            viewport.vscroll_policy = NATURAL;
        }
    }

    static construct {
        typeof (ControllerSelector).ensure ();

        install_action ("controls.reset", null, widget => {
            var self = widget as PreferencesControlsPage;

            self.reset_bindings ();
        });
    }

    ~PreferencesControlsPage () {
        if (gamepad != null) {
            gamepad.notify["device"].disconnect (update_connected_cb);
            gamepad.notify["name"].disconnect (update_connected_cb);
        }
    }

    private string? get_controller_from_runner () {
        var app = GLib.Application.get_default () as Application;
        var window = app.get_window_for_game (game);
        if (window == null)
            return null;

        var runner = window.runner;
        uint n = runner.get_n_players ();

        for (uint i = 0; i < n; i++) {
            var controller_id = runner.get_controller (i)?.id;
            if (controller_id != null)
                return controller_id;
        }

        return null;
    }

    private void update_controller () {
        foreach (var group in groups.get_values ())
            contents.remove (group);

        groups.remove_all ();
        rows = {};

        if (controller == null) {
            config = null;
            return;
        }

        diagram.controller = controller;

        config = new ControlsConfig (controller.id, game);

        try {
            if (game != null)
                config.load_user_game_controls ();
            else
                config.load_user_controls ();
        } catch (Error e) {
            warning ("Failed to load controls: %s", e.message);
        }

        setup_device ();
        populate ();

        if (game == null)
            state_settings.set_string ("last-controller", controller.id);
    }

    [GtkCallback]
    private void notify_device_cb () {
        setup_device ();
        reload_controls ();
    }

    private void setup_device () {
        if (config == null)
            return;

        var item = device_row.selected_item as ControlsDevicesModel.Item;

        if (item.gamepad != null) {
            if (gamepad != null) {
                gamepad.notify["device"].disconnect (update_connected_cb);
                gamepad.notify["name"].disconnect (update_connected_cb);
            }

            gamepad = item.gamepad;

            gamepad_bindings = config.get_bindings_for_gamepad (gamepad) ??
                               controller.get_gamepad_bindings (gamepad);

            keyboard_bindings = null;

            gamepad.notify["device"].connect (update_connected_cb);
            gamepad.notify["name"].connect (update_connected_cb);
        } else {
            keyboard_bindings = config.get_keyboard_bindings () ??
                                controller.get_keyboard_bindings ();

            gamepad = null;
            gamepad_bindings = null;
            current_layer = null;
        }

        state_settings.set_string ("last-input-device", item.to_string ());

        reload_layers ();

        update_connected_cb ();
    }

    private void populate () {
        int i = 0;

        foreach (var section in controller.list_sections ()) {
            bool has_controls = false;

            foreach (var control in section.list_controls ()) {
                if (control.get_control_type () != POINTER) {
                    has_controls = true;
                    break;
                }
            }

            if (!has_controls)
                continue;

            var group = new Adw.PreferencesGroup () {
                title = section.title ?? "",
            };

            contents.insert (group, N_BUILTIN_GROUPS + i);

            groups[section.id] = group;

            foreach (var control in section.list_controls ()) {
                if (control.get_control_type () != POINTER)
                    add_control (control);
            }

            i++;
        }

        reload_controls ();
    }

    private void reload_layers () {
        var selected = current_layer?.layer_id;

        while (true) {
            var row = layers_group.get_row (0);
            if (row == null)
                break;

            layers_group.remove (row);
        }

        layer_rows = {};

        if (gamepad_bindings == null) {
            layers_group.visible = false;
            return;
        }

        var row = new LayerRow.default (gamepad, gamepad_bindings);

        if (selected == null) {
            row.active = true;
            current_layer = row;
        }

        row.activated.connect (layer_activated_cb);

        layers_group.add (row);
        layer_rows += row;

        current_layer = row;

        foreach (var layer in gamepad_bindings.list_layers ()) {
            row = new LayerRow (gamepad, layer);

            if (selected == layer.id) {
                row.active = true;
                current_layer = row;
            }

            row.activated.connect (layer_activated_cb);
            row.renamed.connect (layer_renamed_cb);
            row.removed.connect (layer_removed_cb);
            row.binding_changed.connect (layer_binding_changed_cb);

            row.notify["editing"].connect (() => {
                notify_layer_editing_cb (row);
            });

            layers_group.add (row);
            layer_rows += row;
        }

        var new_row = new Adw.ButtonRow () {
            title = _("New Layer…"),
            start_icon_name = "list-add-symbolic",
        };

        new_row.activated.connect (new_layer_cb);

        layers_group.add (new_row);

        layers_group.visible = true;
    }

    private void layer_activated_cb (LayerRow row) {
        if (row.active) {
            if (gamepad != null && gamepad.device == null)
                return;

            row.editing = true;
            return;
        }

        assert (gamepad != null);

        current_layer = row;

        foreach (var r in layer_rows)
            r.active = (r == row);

        reload_controls ();
    }

    private void layer_binding_changed_cb (LayerRow row) {
        row.editing = false;

        foreach (var r in layer_rows)
            remove_binding_conflicts (r.bindings, row.binding);

        gamepad_bindings.set_layer_binding (row.layer_id, row.binding);

        save_bindings ();
    }

    private void layer_renamed_cb (LayerRow row) {
        gamepad_bindings.set_layer_name (row.layer_id, row.layer_name);
        save_bindings ();
    }

    private void layer_removed_cb (LayerRow row) {
        if (row == current_layer)
            layer_activated_cb (layer_rows[0]);

        gamepad_bindings.remove_layer (row.layer_id);
        save_bindings ();
        reload_layers ();
    }

    private void new_layer_cb () {
        var new_id = Uuid.string_random ();
        var new_name = _("New Layer");

        gamepad_bindings.add_layer (null, new_id, new_name, new GamepadBindings ());
        save_bindings ();
        reload_layers ();

        layer_activated_cb (layer_rows[layer_rows.length - 1]);
    }

    private void add_control (Control control) {
        var qualifiers = control.get_qualifiers ();

        if (qualifiers.length == 0) {
            add_control_with_qualifier (control, null);
            return;
        }

        foreach (var qualifier in qualifiers)
            add_control_with_qualifier (control, qualifier);
    }

    private void add_control_with_qualifier (Control control, string? qualifier) {
        var group = groups[control.section.id];

        assert (group != null);

        var row = new BindingRow (control, qualifier);

        row.notify["editing"].connect (() => {
            notify_editing_cb (row);
        });

        group.add (row);

        rows += row;

        row.activated.connect (() => {
            if (gamepad != null && gamepad.device == null)
                return;

            row.editing = true;
        });

        row.key_added.connect (key_added_cb);
        row.keys_replaced.connect (keys_replaced_cb);
        row.keys_cleared.connect (keys_cleared_cb);

        row.binding_added.connect (binding_added_cb);
        row.bindings_replaced.connect (bindings_replaced_cb);
        row.bindings_cleared.connect (bindings_cleared_cb);
    }

    private void reload_controls () {
        foreach (var row in rows) {
            var control = row.control;
            var qualifier = row.qualifier;

            if (keyboard_bindings != null) {
                var keys = keyboard_bindings.get_keys_for_control (control.id, qualifier);

                row.set_keyboard_bindings (keys);
            } else {
                var effective_bindings = current_layer.bindings;
                var bindings = effective_bindings.get_bindings_for_control (control.id, qualifier);
                GamepadBinding[] filtered_bindings = {};

                foreach (var binding in bindings) {
                    bool has_control;

                    switch (binding.type) {
                        case DPAD:
                            has_control = gamepad.has_dpad ();
                            break;
                        case BUTTON:
                            has_control = gamepad.has_button (binding.button);
                            break;
                        case TRIGGER:
                            has_control = gamepad.has_trigger (binding.trigger);
                            break;
                        case STICK:
                            has_control = gamepad.has_stick (binding.stick);
                            break;
                        default:
                            assert_not_reached ();
                    }

                    if (has_control)
                        filtered_bindings += binding;
                }

                row.set_gamepad_bindings (gamepad, filtered_bindings);
            }
        }

        update_modified ();
    }

    private void notify_editing_cb (BindingRow row) {
        if (row.editing) {
            if (current_row != null && current_row != row) {
                current_row.editing = false;
                diagram.highlight_control (null, null);
            }

            if (current_layer != null)
                current_layer.editing = false;

            current_row = row;

            diagram.highlight_control (current_row.control, current_row.qualifier);
        } else if (row == current_row) {
            current_row = null;
            diagram.highlight_control (null, null);
        }

        update_status_message ();
    }

    private void notify_layer_editing_cb (LayerRow row) {
        if (row.editing && current_row != null) {
            current_row.editing = false;
            current_row = null;
            diagram.highlight_control (null, null);
        }

        update_status_message ();
    }

    private void save_bindings () {
        if (gamepad != null)
            config.set_bindings_for_gamepad (gamepad, gamepad_bindings);
        else
            config.set_keyboard_bindings (keyboard_bindings);

        try {
            config.save_bindings ();
        } catch (Error e) {
            critical ("Failed to save bindings: %s", e.message);
            error_message = e.message;
        }

        update_status_message ();
        update_modified ();

        if ((gamepad != null && gamepad_bindings == null) ||
            (gamepad == null && keyboard_bindings == null)) {
            setup_device ();
        }

        reload_controls ();
        reload_layers ();
    }

    private void reset_bindings () {
        if (gamepad != null)
            gamepad_bindings = null;
        else
            keyboard_bindings = null;

        save_bindings ();
    }

    private void update_modified () {
        modified = config != null && config.has_override ();

        bool device_modified = false;

        if (config != null) {
            if (gamepad != null)
                device_modified = config.get_bindings_for_gamepad (gamepad) != null;
            else
                device_modified = config.get_keyboard_bindings () != null;
        }

        action_set_enabled ("controls.reset", device_modified);
    }

    [GtkCallback]
    private void control_clicked_cb (Control control, Graphene.Rect bounds, double x, double y) {
        string? qualifier = null;
        var type = control.get_control_type ();

        if (type == DPAD || type == STICK) {
            double dx = (x - 0.5) * 2;
            double dy = (y - 0.5) * 2;
            double distance = Math.sqrt (dx * dx + dy * dy);

            if (distance < 0.5) {
                if (type == STICK) {
                    var stick = control as StickControl;

                    if (stick.associated_button != null)
                        control_clicked_cb (stick.associated_button, bounds, x, y);
                }

                return;
            }

            double angle = Math.atan2 (dy, dx);

            var dir = AnalogUtils.find_closest_direction (angle);
            qualifier = dir.to_string ();
        }

        foreach (var row in rows) {
            if (row.control == control && row.qualifier == qualifier) {
                row.grab_focus ();
                row.activate ();
                break;
            }
        }
    }

    private void remove_binding_conflicts (GamepadBindings bindings, GamepadBinding binding) {
        if (bindings.has_binding (binding))
            bindings.unbind (binding);

        foreach (var conflict in binding.get_conflicts ()) {
            if (bindings.has_binding (conflict))
                bindings.unbind (conflict);
        }
    }

    private void remove_layer_conflicts (GamepadBindings bindings, GamepadBinding binding) {
        if (bindings.get_layer (binding) != null)
            bindings.unbind (binding);

        foreach (var conflict in binding.get_conflicts ()) {
            if (bindings.get_layer (conflict) != null)
                bindings.unbind (conflict);
        }
    }

    private void replace_binding (GamepadBinding binding, Control control, string? qualifier) {
        var effective_bindings = current_layer.bindings;

        remove_binding_conflicts (effective_bindings, binding);

        if (current_layer.bindings != gamepad_bindings)
            remove_layer_conflicts (gamepad_bindings, binding);

        string qualified_control;

        if (qualifier != null && !binding.get_ignores_direction ())
            qualified_control = @"$(control.id):$qualifier";
        else
            qualified_control = control.id;

        effective_bindings.bind (binding, qualified_control);
    }

    private void binding_added_cb (BindingRow row, GamepadBinding binding) {
        replace_binding (binding, row.control, row.qualifier);
        save_bindings ();
    }

    private void bindings_replaced_cb (BindingRow row, GamepadBinding[] old_bindings) {
        var effective_bindings = current_layer.bindings;

        foreach (var binding in old_bindings)
            effective_bindings.unbind (binding);

        foreach (var binding in row.get_bindings ())
            replace_binding (binding, row.control, row.qualifier);

        save_bindings ();

        // TODO focus next row
    }

    private void bindings_cleared_cb (BindingRow row, GamepadBinding[] old_bindings) {
        var effective_bindings = current_layer.bindings;

        foreach (var binding in old_bindings)
            effective_bindings.unbind (binding);

        save_bindings ();
    }

    private void replace_key (Keyboard.Key key, Control control, string? qualifier) {
        if (keyboard_bindings.has_binding (key))
            keyboard_bindings.unbind (key);

        string qualified_control;

        if (qualifier != null)
            qualified_control = @"$(control.id):$qualifier";
        else
            qualified_control = control.id;

        keyboard_bindings.bind (key, qualified_control);
    }

    private void key_added_cb (BindingRow row, Keyboard.Key key) {
        replace_key (key, row.control, row.qualifier);
        save_bindings ();
    }

    private void keys_replaced_cb (BindingRow row, Keyboard.Key[] old_keys) {
        foreach (var key in old_keys)
            keyboard_bindings.unbind (key);

        foreach (var key in row.get_keys ())
            replace_key (key, row.control, row.qualifier);

        save_bindings ();

        for (int i = 0; i < rows.length; i++) {
            if (rows[i] == row && i + 1 < rows.length) {
                var next_row = rows[i + 1];

                next_row.grab_focus ();
                next_row.activate ();
            }
        }
    }

    private void keys_cleared_cb (BindingRow row, Keyboard.Key[] old_keys) {
        foreach (var key in old_keys)
            keyboard_bindings.unbind (key);

        save_bindings ();
    }

    private void update_connected_cb () {
        if (gamepad != null && gamepad.device == null) {
            if (current_row != null)
                current_row.editing = false;

            if (current_layer != null)
                current_layer.editing = false;

            error_message = _("Connect %s to change controls").printf (gamepad.name);
        } else {
            error_message = null;
        }

        update_status_message ();
    }

    private void update_status_message () {
        if (current_row != null) {
            if (gamepad != null) {
                status_message = _("Press a control or %s button to cancel").printf (
                    gamepad.gamepad_type.get_button_name (HOME)
                );
                return;
            }

            status_message = _("Press a key or Escape to cancel");
            return;
        }

        if (error_message != null) {
            status_message = error_message;
            return;
        }

        status_message = "";
    }

    [GtkCallback]
    private string get_title_stack_child (bool has_multiple_controllers) {
        return has_multiple_controllers ? "dropdown" : "title";
    }
}
