// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.TriggerControl : Control {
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

    public override void sync_global_state (Control[] controls) {
        double pressure = 0;

        foreach (var control in controls) {
            var trigger = control as TriggerControl;

            pressure += trigger.pressure;
        }

        pressure /= controls.length;

        set_pressure (pressure);
    }

    public double get_pressure () {
        return pressure;
    }

    public void set_pressure (double pressure) {
        this.pressure = pressure;

        invalidate ();
    }
}
