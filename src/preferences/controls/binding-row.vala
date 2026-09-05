// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/controls/binding-row.ui")]
public class Highscore.BindingRow : Gtk.ListBoxRow {
    private const double TRIGGER_THRESHOLD = 0.8;
    private const double STICK_DEADZONE = 0.5;
    private const double DIAGONAL_AREA = Math.PI / 6;

    public signal void key_added (Keyboard.Key key);
    public signal void keys_replaced (Keyboard.Key[] old_keys);
    public signal void keys_cleared (Keyboard.Key[] old_keys);

    public signal void activated ();

    public Control control { get; construct; }
    public string? qualifier { get; construct; }

    public bool editing { get; set; }

    [GtkChild]
    private unowned IconLabel label;
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Gtk.Label placeholder;
    [GtkChild]
    private unowned Gtk.Box bindings_box;
    [GtkChild]
    private unowned Gtk.Label editing_placeholder;
    [GtkChild]
    private unowned Gtk.MenuButton menu_button;

    private bool adding;

    private Keyboard.Key[] keys;

    public BindingRow (Control control, string? qualifier) {
        Object (control: control, qualifier: qualifier);
    }

    construct {
        label.label = control.get_short_name_for_qualifier (qualifier);

        keys = {};

        notify["editing"].connect (update_ui);

        Adw.bind_property_to_css_class (
            this, "editing", this, "editing", SYNC_CREATE
        );
        Adw.bind_property_to_css_class (
            menu_button, "active", this, "has-open-popup", DEFAULT
        );

        WidgetUtils.setup_row_activate_signal (this, "activated");
    }

    static construct {
        install_action ("binding.clear", null, widget => {
            var self = widget as BindingRow;

            self.clear ();
        });

        install_action ("binding.add-key", null, widget => {
            var self = widget as BindingRow;

            self.adding = true;
            self.editing = true;
        });

        install_action ("binding.add-control", null, widget => {
            var self = widget as BindingRow;

            self.adding = true;
            self.editing = true;
        });
    }

    public void set_keyboard_bindings (Keyboard.Key[] keys) {
        this.keys = keys;

        update_ui ();
    }

    public void clear () {
        var old_keys = keys;
        keys = {};
        keys_cleared (old_keys);

        update_ui ();
    }

    public Keyboard.Key[] get_keys () {
        return keys;
    }

    public string get_qualified_control () {
        if (qualifier != null)
            return @"$(control.id):$qualifier";

        return control.id;
    }

    private void update_ui () {
        if (editing) {
            stack.visible_child = editing_placeholder;
            return;
        }

        while (bindings_box.get_first_child () != null)
            bindings_box.remove (bindings_box.get_first_child ());

        if (keys.length > 0) {
            foreach (var key in keys) {
                var keycap = new KeycapDisplay (key);

                bindings_box.append (keycap);
            }

            stack.visible_child = bindings_box;
            return;
        }

        stack.visible_child = placeholder;
    }

    [GtkCallback]
    private bool key_pressed_cb (uint keyval, uint keycode) {
        if (!editing)
            return Gdk.EVENT_PROPAGATE;

        var key = Keyboard.Key.from_keycode (keycode - 8);
        if (key == NONE)
            return Gdk.EVENT_PROPAGATE;

        if (key == ESCAPE) {
            editing = false;
            return Gdk.EVENT_STOP;
        }

        if (adding) {
            if (!(key in keys)) {
                keys += key;
                key_added (key);
            }
        } else {
            var old_keys = keys;
            keys = { key };
            keys_replaced (old_keys);
        }

        adding = false;
        editing = false;

        return Gdk.EVENT_STOP;
    }

    [GtkCallback]
    private void focus_leave_cb () {
        editing = false;
    }
}
