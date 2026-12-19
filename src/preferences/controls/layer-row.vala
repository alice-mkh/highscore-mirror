// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/controls/layer-row.ui")]
public class Highscore.LayerRow : Gtk.ListBoxRow {
    private const double TRIGGER_THRESHOLD = 0.8;

    public signal void activated ();
    public signal void renamed ();
    public signal void removed ();
    public signal void binding_changed ();

    public GamepadBinding? binding { get; construct set; }
    public string? layer_id { get; construct; }
    public string? layer_name { get; construct set; }
    public GamepadBindings? bindings { get; construct set; }
    public bool is_default { get; construct; }

    public Gamepad gamepad { get; set; }

    public bool editing { get; set; }

    public bool active { get; set; }

    [GtkChild]
    private unowned Gtk.Label label;
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Gtk.Label placeholder;
    [GtkChild]
    private unowned Gtk.Image control_icon;
    [GtkChild]
    private unowned Gtk.Label editing_placeholder;
    [GtkChild]
    private unowned Gtk.MenuButton menu_button;

    public LayerRow (Gamepad gamepad, GamepadBindings.Layer layer) {
        Object (
            gamepad: gamepad,
            binding: layer.binding,
            layer_id: layer.id,
            layer_name: layer.name,
            bindings: layer.bindings,
            is_default: false
        );
    }

    public LayerRow.default (Gamepad gamepad, GamepadBindings bindings) {
        Object (
            gamepad: gamepad,
            binding: null,
            layer_id: null,
            layer_name: _("Default"),
            bindings: bindings,
            is_default: true
        );
    }

    construct {
        label.label = name;

        if (!is_default) {
            notify["gamepad"].connect (update_ui);
            notify["binding"].connect (update_ui);
            notify["editing"].connect (notify_editing_cb);

            bind_property (
                "editing", menu_button, "visible", SYNC_CREATE | INVERT_BOOLEAN
            );
        } else {
            stack.visible = false;
            menu_button.visible = false;
        }

        Adw.bind_property_to_css_class (
            this, "editing", this, "editing", SYNC_CREATE
        );
        Adw.bind_property_to_css_class (
            this, "active", this, "active", SYNC_CREATE
        );
        Adw.bind_property_to_css_class (
            menu_button, "active", this, "has-open-popup", DEFAULT
        );

        WidgetUtils.setup_row_activate_signal (this, "activated");
    }

    private void notify_editing_cb () {
        update_ui ();

        if (editing)
            add_css_class ("editing");
        else
            remove_css_class ("editing");

        if (gamepad != null) {
            if (editing)
                connect_gamepad ();
            else
                disconnect_gamepad ();
        }
    }

    static construct {
        install_action (
            "layer.rename", null,
            (Gtk.WidgetActionActivateFunc) rename_cb
        );

        install_action (
            "layer.remove", null,
            (Gtk.WidgetActionActivateFunc) remove
        );
    }

    private void rename_cb () {
        rename.begin ();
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

    [GtkCallback]
    private bool key_pressed_cb (uint keyval, uint keycode) {
        if (!editing)
            return Gdk.EVENT_PROPAGATE;

        var key = Keyboard.Key.from_keycode (keycode - 8);
        if (key == ESCAPE) {
            editing = false;
            return Gdk.EVENT_STOP;
        }

        return Gdk.EVENT_PROPAGATE;
    }

    [GtkCallback]
    private void focus_leave_cb () {
        editing = false;
    }

    private async void rename () {
        var dialog = new Adw.AlertDialog (
            _("Rename"), _("Enter new name for %s".printf (layer_name))
        );

        dialog.add_response ("cancel", _("_Cancel"));
        dialog.add_response ("rename", _("_Rename"));

        dialog.set_response_appearance ("rename", SUGGESTED);

        dialog.default_response = "rename";

        var group = new Adw.PreferencesGroup ();
        var entry = new Adw.EntryRow () {
            title = _("Enter Name"),
            activates_default = true,
            text = layer_name,
        };
        group.add (entry);

        dialog.set_response_enabled ("rename", false);

        entry.notify["text"].connect (rename_notify_text_cb);

        dialog.extra_child = group;

        var response = yield dialog.choose (this, null);

        if (response == "rename") {
            layer_name = entry.text.strip ();
            renamed ();
        }
    }

    private void rename_notify_text_cb (Object object, ParamSpec pspec) {
        var entry = object as Gtk.Editable;
        var dialog = entry.get_ancestor (typeof (Adw.AlertDialog)) as Adw.AlertDialog;

        bool valid = entry.text.strip () != "";

        dialog.set_response_enabled ("rename", valid);

        if (valid)
            entry.remove_css_class ("error");
        else
            entry.add_css_class ("error");
    }

    private void remove_idle_cb () {
        removed ();
    }

    public void remove () {
        Idle.add_once (remove_idle_cb);
    }

    private void update_ui () {
        if (is_default)
            return;

        if (editing) {
            stack.visible_child = editing_placeholder;
            return;
        }

        if (binding == null) {
            stack.visible_child = placeholder;
            return;
        }

        if (control_icon.icon_name != null) {
            control_icon.remove_css_class (
                control_icon.icon_name.replace ("gamepad-", "").replace ("-symbolic", "")
            );
        }

        var icon_name = get_icon_name ();

        control_icon.icon_name = icon_name;
        control_icon.tooltip_text = get_icon_tooltip ();

        control_icon.add_css_class (
            icon_name.replace ("gamepad-", "").replace ("-symbolic", "")
        );

        stack.visible_child = control_icon;
    }

    private string get_icon_name () {
        switch (binding.type) {
            case BUTTON:
                return gamepad.gamepad_type.get_button_icon_name (binding.button);
            case TRIGGER:
                return gamepad.gamepad_type.get_trigger_icon_name (binding.trigger);
            default:
                return "";
        }
    }

    private string get_icon_tooltip () {
        switch (binding.type) {
            case BUTTON:
                return gamepad.gamepad_type.get_button_display_name (binding.button);
            case TRIGGER:
                return gamepad.gamepad_type.get_trigger_display_name (binding.trigger);
            default:
                return "";
        }
    }

    [GtkCallback]
    private bool icon_query_tooltip_cb (
        Gtk.Widget widget,
        int x,
        int y,
        bool keyboard_mode,
        Gtk.Tooltip tooltip
    ) {
        tooltip.set_custom (new IconLabel (get_icon_tooltip ()));

        return Gdk.EVENT_STOP;
    }

    private void button_pressed_cb (Gamepad.Button button) {
        binding = GamepadBinding.for_button (button);
        binding_changed ();
    }

    private void trigger_moved_cb (Gamepad.Trigger trigger, double pressure) {
        if (pressure < TRIGGER_THRESHOLD)
            return;

        binding = GamepadBinding.for_trigger (trigger);
        binding_changed ();
    }

    private void connect_gamepad () {
        gamepad.button_pressed.connect (button_pressed_cb);
        gamepad.trigger_moved.connect (trigger_moved_cb);
    }

    private void disconnect_gamepad () {
        gamepad.button_pressed.disconnect (button_pressed_cb);
        gamepad.trigger_moved.disconnect (trigger_moved_cb);
    }
}
