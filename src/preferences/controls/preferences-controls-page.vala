// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/controls/preferences-controls-page.ui")]
public class Highscore.PreferencesControlsPage : Adw.NavigationPage {
    private const int N_BUILTIN_GROUPS = 0;

    public Game? game { get; construct; }

    public PlatformController controller { get; set; }

    public KeyboardBindings? keyboard_bindings { get; private set; }

    public string status_message { get; set; }

    public bool modified { get; private set; }

    [GtkChild]
    private unowned ControllerSelector controller_selector;
    [GtkChild]
    private unowned Adw.PreferencesPage contents;
    [GtkChild]
    private unowned ControlsDiagram diagram;

    private HashTable<string, Adw.PreferencesGroup> groups;
    private BindingRow[] rows;
    private ControlsConfig config;

    private BindingRow? current_row;
    private Settings settings;
    private Settings state_settings;
    private string? error_message;

    public PreferencesControlsPage (Game? game) {
        Object (game: game);
    }

    construct {
        settings = new Settings ("app.drey.Highscore");

        if (game != null) {
            var controller_type = get_controller_from_runner ();

            if (controller_type == null)
                controller_type = game.platform.get_effective_controller (game);

            if (controller_type != null)
                controller_selector.try_select_controller (controller_type);
        } else {
            state_settings = new Settings ("app.drey.Highscore.state");

            if (state_settings.get_user_value ("last-controller") != null) {
                var last_controller = state_settings.get_string ("last-controller");

                controller_selector.try_select_controller (last_controller);
            }
        }

        groups = new HashTable<string, Adw.PreferencesGroup> (str_hash, str_equal);
        rows = {};

        update_controller ();

        notify["controller"].connect (update_controller);

        var child = contents.get_first_child ().get_first_child ();

        if (child is Gtk.Viewport) {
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

    private string? get_controller_from_runner () {
        var app = GLib.Application.get_default () as Application;
        var window = app.get_window_for_game (game);
        if (window == null)
            return null;

        var runner = window.runner;
        uint n = runner.get_n_players ();

        for (uint i = 0; i < n; i++) {
            var controller_type = runner.get_controller_type (i);
            if (controller_type != null)
                return controller_type;
        }

        return null;
    }

    private void update_controller () {
        Adw.PreferencesGroup? group;
        while ((group = contents.get_group (N_BUILTIN_GROUPS)) != null)
            contents.remove (group);

        groups.remove_all ();
        rows = {};

        if (controller == null) {
            config = null;
            return;
        }

        diagram.controller = controller;

        config = new ControlsConfig (controller.id, game);

        setup_device ();
        populate ();

        if (game == null)
            state_settings.set_string ("last-controller", controller.id);
    }

    private void setup_device () {
        keyboard_bindings = controller.get_keyboard_bindings ();
    }

    private void populate () {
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

            contents.add (group);

            groups[section.id] = group;

            foreach (var control in section.list_controls ()) {
                if (control.get_control_type () != POINTER)
                    add_control (control);
            }
        }

        reload_controls ();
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
            row.editing = true;
        });

        row.key_added.connect (key_added_cb);
        row.keys_replaced.connect (keys_replaced_cb);

        row.cleared.connect (cleared_cb);
    }

    private void reload_controls () {
        foreach (var row in rows) {
            var control = row.control;
            var qualifier = row.qualifier;

            var keys = keyboard_bindings.get_keys_for_control (control.id, qualifier);

            row.set_keyboard_bindings (keys);
        }

        update_modified ();
    }

    private void notify_editing_cb (BindingRow row) {
        if (row.editing) {
            if (current_row != null && current_row != row) {
                current_row.editing = false;
                diagram.highlight_control (null, null);
            }

            current_row = row;

            diagram.highlight_control (current_row.control, current_row.qualifier);
        } else if (row == current_row) {
            current_row = null;
            diagram.highlight_control (null, null);
        }

        update_status_message ();
    }

    private void save_bindings (BindingRow last_row) {
        var key_to_row = new HashTable<Keyboard.Key, BindingRow> (direct_hash, direct_equal);

        // Remove duplicates
        foreach (var row in rows) {
            foreach (var key in row.get_keys ()) {
                if (key in key_to_row) {
                    var other_row = key_to_row[key];

                    // Prioritize keys from the last row, so that if we have
                    // duplicates, we remove the keys from the other row,
                    // not from this one
                    if (other_row == last_row)
                        other_row = row;

                    Keyboard.Key[] filtered_keys = {};

                    foreach (var k in other_row.get_keys ()) {
                        if (k != key)
                            filtered_keys += k;
                    }

                    other_row.set_keyboard_bindings (filtered_keys);
                }

                key_to_row[key] = row;
            }
        }

        var bindings = new KeyboardBindings ();

        foreach (var row in rows) {
            string qualified_string;

            if (row.qualifier != null)
                qualified_string = @"$(row.control.id):$(row.qualifier)";
            else
                qualified_string = row.control.id;

            foreach (var key in row.get_keys ())
                bindings.bind (key, qualified_string);
        }

        keyboard_bindings = bindings;

        config.set_keyboard_bindings (keyboard_bindings);

        try {
            config.save_bindings ();
        } catch (Error e) {
            critical ("Failed to save bindings: %s", e.message);
            error_message = e.message;
        }

        update_status_message ();
        update_modified ();
    }

    private void reset_bindings () {
        config.set_keyboard_bindings (null);
        try {
            config.save_bindings ();
        } catch (Error e) {
            critical ("Failed to save bindings: %s", e.message);
            error_message = e.message;
        }

        update_status_message ();

        setup_device ();
        reload_controls ();
    }

    private void update_modified () {
        modified = config != null && config.has_override ();
        action_set_enabled ("controls.reset", modified);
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

    private void key_added_cb (BindingRow row, Keyboard.Key key) {
        save_bindings (row);
    }

    private void keys_replaced_cb (BindingRow row) {
        save_bindings (row);

        for (int i = 0; i < rows.length; i++) {
            if (rows[i] == row && i + 1 < rows.length) {
                var next_row = rows[i + 1];

                next_row.grab_focus ();
                next_row.activate ();
            }
        }
    }

    private void cleared_cb (BindingRow row) {
        save_bindings (row);
    }

    private void update_status_message () {
        if (current_row != null) {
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
