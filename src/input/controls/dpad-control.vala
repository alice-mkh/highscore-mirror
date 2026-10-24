// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.DpadControl : Control {
    public DpadBehavior behavior { get; set; }

    private int x;
    private int y;

    public DpadControl (string id, string name) {
        Object (id: id, name: name);
    }

    public override ControlType get_control_type () {
        return DPAD;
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
        int x = 0, y = 0;

        foreach (var control in controls) {
            var dpad = control as DpadControl;

            x += dpad.x;
            y += dpad.y;
        }

        x = x.clamp (-1, 1);
        y = y.clamp (-1, 1);

        set_pressed (x, y);
    }

    public bool get_pressed (InputDirection dir) {
        if (dir == UP || dir == DOWN)
            return y == dir.get_y ();

        if (dir == LEFT || dir == RIGHT)
            return x == dir.get_x ();

        assert_not_reached ();
    }

    public int get_x () {
        return x;
    }

    public int get_y () {
        return y;
    }

    public void set_pressed (int x, int y) {
        if (this.x == x && this.y == y)
            return;

        this.x = x;
        this.y = y;

        invalidate ();
    }
}
