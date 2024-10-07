// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.WheelControl : Control {
    public signal void rotated (Runner runner, uint player, double delta);

    public WheelControl (string id, string name) {
        Object (id: id, name: name);
    }

    public override ControlType get_control_type () {
        return WHEEL;
    }
}
