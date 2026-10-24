// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.StickControl : Control {
    public unowned ButtonControl associated_button { get; set; }

    private double x;
    private double y;

    public StickControl (string id, string name) {
        Object (id: id, name: name);
    }

    public override ControlType get_control_type () {
        return STICK;
    }

    public override string[] get_qualifiers () {
        return {
            InputDirection.UP.to_string (),
            InputDirection.LEFT.to_string (),
            InputDirection.DOWN.to_string (),
            InputDirection.RIGHT.to_string (),
        };
    }

    public override string get_name_for_qualifier (string? qualifier) {
        if (qualifier != null) {
            var direction = InputDirection.from_string (qualifier);
            if (direction != null)
                return "%s (%s)".printf (name, direction.get_symbol ());
        }

        return name;
    }

    public override string get_short_name_for_qualifier (string? qualifier) {
        if (qualifier != null) {
            var direction = InputDirection.from_string (qualifier);
            if (direction != null)
                return direction.get_display_name ();
        }

        return name;
    }

    public override void sync_global_state (Control[] controls) {
        double x = 0, y = 0;

        foreach (var control in controls) {
            var stick = control as StickControl;

            x += stick.x;
            y += stick.y;
        }

        x /= controls.length;
        y /= controls.length;

        set_position (x, y);
    }

    public double get_x () {
        return x;
    }

    public double get_y () {
        return y;
    }

    public void set_position (double x, double y) {
        this.x = x;
        this.y = y;

        invalidate ();
    }
}
