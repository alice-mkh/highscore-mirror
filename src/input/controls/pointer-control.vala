// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PointerControl : Control {
    public signal void pressed (double x, double y);
    public signal void moved (double x, double y);
    public signal void released ();

    private double x;
    private double y;
    private bool is_pressed;

    public PointerControl (string id, string name) {
        Object (id: id, name: name);
    }

    public override ControlType get_control_type () {
        return POINTER;
    }

    public override string[] get_qualifiers () {
        return {};
    }

    public override string get_name_for_qualifier (string? qualifier) {
        return name;
    }

    public override string get_short_name_for_qualifier (string? qualifier) {
        return name;
    }

    public void set_pressed (double x, double y) {
        this.x = x;
        this.y = y;
        is_pressed = true;

        invalidate ();
    }

    public void set_released () {
        if (!is_pressed)
            return;

        is_pressed = false;

        invalidate ();
    }

    public double get_x () {
        return x;
    }

    public double get_y () {
        return y;
    }

    public bool get_pressed () {
        return is_pressed;
    }
}
