// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadMapTriggerPopover : GamepadMapPopover {
    public const double DEADZONE = 0.5;

    public Gamepad.Trigger trigger { get; construct; }

    private unowned Gtk.Button unset_btn;

    public GamepadMapTriggerPopover (GamepadMappingEditor editor, GamepadType gamepad_type, Gamepad.Trigger trigger) {
        Object (editor: editor, gamepad_type: gamepad_type, trigger: trigger);
    }

    construct {
        var box = new Gtk.Box (VERTICAL, 18) {
            margin_top = 12,
            margin_bottom = 6,
            margin_start = 6,
            margin_end = 6,
        };

        var icon = new Gtk.Image.from_icon_name ("gamepad-map-button") {
            pixel_size = 48,
        };
        icon.add_css_class ("dimmed");
        box.append (icon);

        string text;

        if (gamepad_type.has_digital_triggers)
            text = _("Press the %s button").printf (gamepad_type.get_trigger_name (trigger));
        else
            text = _("Press the %s trigger").printf (gamepad_type.get_trigger_name (trigger));

        box.append (new Gtk.Label (text));

        child = box;

        var unset_btn = new Gtk.Button.with_mnemonic (_("_Unset"));
        unset_btn.visible = editor.has_binding (trigger.get_sdl_name ());
        unset_btn.add_css_class ("destructive-action");
        box.append (unset_btn);

        unset_btn.clicked.connect (unset_clicked_cb);

        this.unset_btn = unset_btn;

        control_id = gamepad_type.get_trigger_id (trigger);
    }

    private void unset_clicked_cb () {
        editor.unmap (trigger.get_sdl_name ());
        editor.save_mapping ();
        unset_btn.visible = false;
        popdown ();
    }

    protected override void button_pressed_cb (uint index) {
    }

    protected override void button_released_cb (uint index) {
        editor.map_to_button (trigger.get_sdl_name (), index);
        unset_btn.visible = true;
        editor.save_mapping ();
        popdown ();
    }

    protected override void absolute_axis_changed_cb (uint index, double value) {
        if (-DEADZONE < value < DEADZONE)
            return;

        editor.map_to_axis (trigger.get_sdl_name (), index, 0);
        editor.save_mapping ();
        unset_btn.visible = true;
        popdown ();
    }

    protected override void hat_axis_changed_cb (uint index, int8 value) {
        if (value == 0)
            return;

        editor.map_to_hat (trigger.get_sdl_name (), index, value);
        editor.save_mapping ();
        unset_btn.visible = true;
        popdown ();
    }
}
