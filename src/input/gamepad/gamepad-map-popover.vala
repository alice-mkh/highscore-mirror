// This file is part of Highscore. License: GPL-3.0-or-later

internal abstract class Highscore.GamepadMapPopover : Gtk.Popover {
    public GamepadMappingEditor editor { get; construct; }
    public GamepadType gamepad_type { get; construct; }
    public string control_id { get; protected set; }

    construct {
        editor.gamepad.device.unmapped_button_pressed.connect (button_pressed_cb);
        editor.gamepad.device.unmapped_button_released.connect (button_released_cb);
        editor.gamepad.device.unmapped_absolute_axis_changed.connect (absolute_axis_changed_cb);
        editor.gamepad.device.unmapped_hat_axis_changed.connect (hat_axis_changed_cb);
    }

    public void disconnect_gamepad () {
        editor.gamepad.device.unmapped_button_pressed.disconnect (button_pressed_cb);
        editor.gamepad.device.unmapped_button_released.disconnect (button_released_cb);
        editor.gamepad.device.unmapped_absolute_axis_changed.disconnect (absolute_axis_changed_cb);
        editor.gamepad.device.unmapped_hat_axis_changed.disconnect (hat_axis_changed_cb);
    }

    protected abstract void button_pressed_cb (uint index);
    protected abstract void button_released_cb (uint index);
    protected abstract void absolute_axis_changed_cb (uint index, double value);
    protected abstract void hat_axis_changed_cb (uint index, int8 value);
}
