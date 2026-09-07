// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/controls/binding-row.ui")]
public class Highscore.BindingRow : Gtk.ListBoxRow {
    private const double TRIGGER_THRESHOLD = 0.8;
    private const double STICK_DEADZONE = 0.5;
    private const double DIAGONAL_AREA = Math.PI / 6;

    public signal void key_added (Keyboard.Key key);
    public signal void keys_replaced (Keyboard.Key[] old_keys);
    public signal void keys_cleared (Keyboard.Key[] old_keys);

    public signal void binding_added (GamepadBinding binding);
    public signal void bindings_replaced (GamepadBinding[] old_bindings);
    public signal void bindings_cleared (GamepadBinding[] old_bindings);

    public signal void activated ();

    public Control control { get; construct; }
    public string? qualifier { get; construct; }

    public Gamepad? gamepad { get; set; }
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

    private bool block_update_ui;
    private bool adding;

    private Keyboard.Key[] keys;
    private GamepadBinding[] bindings;

    public BindingRow (Control control, string? qualifier) {
        Object (control: control, qualifier: qualifier);
    }

    construct {
        label.label = control.get_short_name_for_qualifier (qualifier);

        keys = {};
        bindings = {};

        notify["gamepad"].connect (update_ui);

        notify["editing"].connect (() => {
            update_ui ();

            if (gamepad != null) {
                if (editing)
                    connect_gamepad ();
                else
                    disconnect_gamepad ();
            }
        });

        Adw.bind_property_to_css_class (
            this, "editing", this, "editing", SYNC_CREATE
        );
        Adw.bind_property_to_css_class (
            menu_button, "active", this, "has-open-popup", DEFAULT
        );

        WidgetUtils.setup_row_activate_signal (this, "activated");

        notify["gamepad"].connect (update_device);

        update_device ();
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

    protected override void map () {
        base.map ();

        if (gamepad != null && editing)
            connect_gamepad ();
    }

    protected override void unmap () {
        if (gamepad != null && editing)
            disconnect_gamepad ();

        base.unmap ();
    }

    public void set_keyboard_bindings (Keyboard.Key[] keys) {
        block_update_ui = true;

        this.keys = keys;
        gamepad = null;
        bindings = {};

        block_update_ui = false;

        update_ui ();
    }

    public void set_gamepad_bindings (Gamepad gamepad, GamepadBinding[] bindings) {
        block_update_ui = true;

        this.gamepad = gamepad;
        this.bindings = bindings;
        keys = {};

        block_update_ui = false;

        update_ui ();
    }

    public void clear () {
        block_update_ui = true;

        if (bindings.length > 0) {
            var old_bindings = bindings;
            bindings = {};
            bindings_cleared (old_bindings);
        }

        if (keys.length > 0) {
            var old_keys = keys;
            keys = {};
            keys_cleared (old_keys);
        }

        block_update_ui = false;

        update_ui ();
    }

    public Keyboard.Key[] get_keys () {
        return keys;
    }

    public GamepadBinding[] get_bindings () {
        return bindings;
    }

    public new void add_binding (GamepadBinding binding) {
        bindings += binding;

        update_ui ();
    }

    public void add_key (Keyboard.Key key) {
        keys += key;

        update_ui ();
    }

    private void update_ui () {
        if (block_update_ui)
            return;

        if (editing) {
            stack.visible_child = editing_placeholder;
            return;
        }

        while (bindings_box.get_first_child () != null)
            bindings_box.remove (bindings_box.get_first_child ());

        if (gamepad != null && bindings.length > 0) {
            foreach (var binding in bindings) {
                if (bindings_box.get_first_child () != null) {
                    var label = new Gtk.Label ("/");
                    label.add_css_class ("dimmed");

                    bindings_box.append (label);
                }

                var icon_name = get_icon_name (binding);
                var icon = new Gtk.Image () {
                    has_tooltip = true,
                    icon_name = icon_name,
                    tooltip_text = get_icon_tooltip (binding),
                };

                icon.query_tooltip.connect (icon_query_tooltip_cb);

                icon.add_css_class ("gamepad-icon");
                icon.add_css_class (
                    icon_name.replace ("gamepad-", "").replace ("-symbolic", "")
                );

                bindings_box.append (icon);
            }

            stack.visible_child = bindings_box;
            return;
        }

        if (keys.length > 0) {
            foreach (var key in keys) {
                if (bindings_box.get_first_child () != null) {
                    var label = new Gtk.Label ("/");
                    label.add_css_class ("dimmed");

                    bindings_box.append (label);
                }

                var keycap = new KeycapDisplay (key);

                bindings_box.append (keycap);
            }

            stack.visible_child = bindings_box;
            return;
        }

        stack.visible_child = placeholder;
    }

    private string get_icon_name (GamepadBinding binding) {
        switch (binding.type) {
            case DPAD:
                InputDirection? dir = binding.direction;

                if (qualifier != null)
                    dir = InputDirection.from_string (qualifier);

                return gamepad.gamepad_type.get_dpad_icon_name (dir);
            case BUTTON:
                return gamepad.gamepad_type.get_button_icon_name (binding.button);
            case TRIGGER:
                return gamepad.gamepad_type.get_trigger_icon_name (binding.trigger);
            case STICK:
                InputDirection? dir = binding.direction;

                if (dir == null && qualifier != null)
                    dir = InputDirection.from_string (qualifier);

                return gamepad.gamepad_type.get_stick_icon_name (
                    binding.stick, dir
                );
            default:
                assert_not_reached ();
        }
    }

    private string get_icon_tooltip (GamepadBinding binding) {
        switch (binding.type) {
            case DPAD:
                InputDirection? dir = binding.direction;

                if (qualifier != null)
                    dir = InputDirection.from_string (qualifier);

                return gamepad.gamepad_type.get_dpad_name (dir);
            case BUTTON:
                return gamepad.gamepad_type.get_button_display_name (binding.button);
            case TRIGGER:
                return gamepad.gamepad_type.get_trigger_display_name (binding.trigger);
            case STICK:
                InputDirection? dir = binding.direction;

                if (dir == null && qualifier != null)
                    dir = InputDirection.from_string (qualifier);

                return gamepad.gamepad_type.get_stick_name (
                    binding.stick, dir
                );
            default:
                assert_not_reached ();
        }
    }

    private bool icon_query_tooltip_cb (
        Gtk.Widget widget,
        int x,
        int y,
        bool keyboard_mode,
        Gtk.Tooltip tooltip
    ) {
        var icon = widget as Gtk.Image;

        tooltip.set_custom (new IconLabel (icon.tooltip_text));

        return Gdk.EVENT_STOP;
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

        if (gamepad != null)
            return Gdk.EVENT_PROPAGATE;

        if (adding) {
            keys += key;
            key_added (key);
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

    private inline void set_binding (GamepadBinding binding) {
        if (adding) {
            bindings += binding;
            binding_added (binding);
        } else {
            var old_bindings = bindings;
            bindings = { binding };
            bindings_replaced (old_bindings);
        }

        adding = false;
        editing = false;
    }

    private void button_pressed_cb (Gamepad.Button button) {
        var type = control.get_control_type ();
        GamepadBinding binding;

        // Make sure dpad is bound to the entire dpad/stick
        if (button.get_direction () != null && (type == DPAD || type == STICK))
            binding = GamepadBinding.for_dpad ();
        else
            binding = GamepadBinding.for_button (button);

        set_binding (binding);
    }

    private void trigger_moved_cb (Gamepad.Trigger trigger, double pressure) {
        if (pressure < TRIGGER_THRESHOLD)
            return;

        var binding = GamepadBinding.for_trigger (trigger);

        set_binding (binding);
    }

    public void stick_moved_cb (Gamepad.Stick stick, double x, double y) {
        double length = Math.sqrt (x * x + y * y);
        double angle = Math.atan2 (y, x);

        if (length <= STICK_DEADZONE)
            return;

        InputDirection? dir = null;

        var control_type = control.get_control_type ();
        if (control_type != DPAD && control_type != STICK) {
            foreach (var d in InputDirection.all ()) {
                if (AnalogUtils.is_pointing_at_direction (angle, DIAGONAL_AREA, d)) {
                    dir = d;
                    break;
                }
            }

            if (dir == null)
                return;
        }

        var binding = GamepadBinding.for_stick (stick, dir);

        set_binding (binding);
    }

    private void connect_gamepad () {
        gamepad.button_pressed.connect (button_pressed_cb);
        gamepad.trigger_moved.connect (trigger_moved_cb);
        gamepad.stick_moved.connect (stick_moved_cb);
    }

    private void disconnect_gamepad () {
        gamepad.button_pressed.disconnect (button_pressed_cb);
        gamepad.trigger_moved.disconnect (trigger_moved_cb);
        gamepad.stick_moved.disconnect (stick_moved_cb);
    }

    private void update_device () {
        if (gamepad != null) {
            editing_placeholder.label = _("Press a control");
            action_set_enabled ("binding.add-control", true);
            action_set_enabled ("binding.add-key", false);
        } else {
            editing_placeholder.label = _("Press a key");
            action_set_enabled ("binding.add-control", false);
            action_set_enabled ("binding.add-key", true);
        }
    }

    public void remove_key (Keyboard.Key key) {
        Keyboard.Key[] filtered_keys = {};

        foreach (var k in keys) {
            if (k != key)
                filtered_keys += k;
        }

        block_update_ui = true;
        keys = filtered_keys;
        block_update_ui = false;

        update_ui ();
    }

    public void remove_gamepad_binding (GamepadBinding binding) {
        GamepadBinding[] filtered_bindings = {};

        foreach (var b in bindings) {
            if (!(GamepadBinding.equal (binding, b)))
                filtered_bindings += b;
        }

        block_update_ui = true;
        bindings = filtered_bindings;
        block_update_ui = false;

        update_ui ();
    }
}
