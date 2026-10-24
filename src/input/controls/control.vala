// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.Control : Object {
    public enum ControlType {
        BUTTON,
        DPAD,
        STICK,
        TRIGGER,
        POINTER,
        ROTARY;

        public static ControlType? from_string (string str) {
            if (str == "button")
                return BUTTON;
            if (str == "dpad")
                return DPAD;
            if (str == "stick")
                return STICK;
            if (str == "trigger")
                return TRIGGER;
            if (str == "pointer")
                return POINTER;
            if (str == "rotary")
                return ROTARY;

            return null;
        }
    }

    public string id { get; construct; }
    public string name { get; construct; }

    public unowned ControlSection section { get; set; }
    public ControlColor color { get; set; default = DEFAULT; }
    public string label_id { get; set; }

    public bool enabled { get; set; default = true; }

    public abstract ControlType get_control_type ();

    public abstract string[] get_qualifiers ();

    public abstract string get_name_for_qualifier (string? qualifier);
    public abstract string get_short_name_for_qualifier (string? qualifier);

    public abstract void sync_global_state (Control[] controls);

    construct {
        label_id = id;
    }

    protected void invalidate () {
        section.controller.invalidate (id);
    }
}
