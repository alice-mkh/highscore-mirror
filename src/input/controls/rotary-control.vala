// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.RotaryControl : Control {
    public signal void rotated (double delta);

    private double delta;

    public RotaryControl (string id, string name) {
        Object (id: id, name: name);
    }

    public override ControlType get_control_type () {
        return ROTARY;
    }

    public override string[] get_qualifiers () {
        return {
            RotaryDirection.LEFT.to_string (),
            RotaryDirection.RIGHT.to_string (),
        };
    }

    public override string get_name_for_qualifier (string? qualifier) {
        if (qualifier != null) {
            var direction = RotaryDirection.from_string (qualifier);
            if (direction != null)
                return "%s (%s)".printf (name, direction.get_symbol ());
        }

        return name;
    }

    public override string get_short_name_for_qualifier (string? qualifier) {
        if (qualifier != null) {
            var direction = RotaryDirection.from_string (qualifier);
            if (direction != null)
                return direction.get_display_name ();
        }

        return name;
    }

    public void rotate_by (double delta) {
        this.delta = delta;

        invalidate ();
    }

    public void stop () {
        delta = 0;

        invalidate ();
    }

    public double get_delta () {
        return delta;
    }
}
