// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadMapButtonPopover : GamepadMapPopover {
    public Gamepad.Button button { get; construct; }

    private unowned GamepadMapButtonSection section;

    public GamepadMapButtonPopover (GamepadMappingEditor editor, GamepadType gamepad_type, Gamepad.Button button) {
        Object (editor: editor, gamepad_type: gamepad_type, button: button);
    }

    construct {
        var section = new GamepadMapButtonSection (
            editor, button, "gamepad-map-button",
            _("Press the %s button").printf (gamepad_type.get_button_name (button))
        );
        section.save_and_close.connect (save_and_close_cb);

        this.section = section;

        child = section;

        control_id = gamepad_type.get_button_id (button);
    }

    private void save_and_close_cb () {
        editor.save_mapping ();
        popdown ();
    }

    protected override void button_pressed_cb (uint index) {
        section.button_pressed_cb (index);
    }

    protected override void button_released_cb (uint index) {
        section.button_released_cb (index);
    }

    protected override void absolute_axis_changed_cb (uint index, double value) {
        section.absolute_axis_changed_cb (index, value);
    }

    protected override void hat_axis_changed_cb (uint index, int8 value) {
        section.hat_axis_changed_cb (index, value);
    }
}
