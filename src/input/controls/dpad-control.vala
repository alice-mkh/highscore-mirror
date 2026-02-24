// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.DpadControl : Control {
    public signal void activate (Runner runner, uint player, InputDirection direction, bool pressed);

    public DpadControl (string id, string name) {
        Object (id: id, name: name);
    }

    public override ControlType get_control_type () {
        return DPAD;
    }

    public override string get_name_for_qualifier (string? qualifier) {
        if (qualifier != null) {
            var direction = InputDirection.from_string (qualifier);
            if (direction != null)
                return "%s (%s)".printf (name, direction.get_display_name ());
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
}
