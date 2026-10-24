// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ButtonControl : Control {
    public signal void activate (bool pressed);

    public string? short_name { get; construct; }
    public unowned StickControl associated_stick { get; set; }

    private bool pressed;

    public ButtonControl (string id, string name, string? short_name = null) {
        Object (id: id, name: name, short_name: short_name);
    }

    public override ControlType get_control_type () {
        return BUTTON;
    }

    public override string[] get_qualifiers () {
        return {};
    }

    public override string get_name_for_qualifier (string? qualifier) {
        return name;
    }

    public override string get_short_name_for_qualifier (string? qualifier) {
        return short_name ?? name;
    }

    public override void sync_global_state (Control[] controls) {
        bool pressed = false;

        foreach (var control in controls) {
            var button = control as ButtonControl;

            pressed |= button.pressed;
        }

        set_pressed (pressed);
    }

    public bool get_pressed () {
        return pressed;
    }

    public void set_pressed (bool pressed) {
        if (pressed == this.pressed)
            return;

        this.pressed = pressed;

        invalidate ();

        if (section.global && section.controller.player != Controller.GLOBAL_PLAYER)
            return;

        activate (pressed);
    }
}
