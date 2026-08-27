// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.TriggerControl : Control {
    public signal void moved (Runner runner, uint player, double pressure);

    public string? short_name { get; construct; }

    private double pressure;

    public TriggerControl (string id, string name, string? short_name = null) {
        Object (id: id, name: name, short_name: short_name);
    }

    public override ControlType get_control_type () {
        return TRIGGER;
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

    public double get_pressure () {
        return pressure;
    }

    public void set_pressure (double pressure) {
        this.pressure = pressure;
    }
}
