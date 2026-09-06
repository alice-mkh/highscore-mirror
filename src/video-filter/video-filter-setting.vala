// This file is part of Highscore. License: GPL-3.0-or-later

internal abstract class Highscore.VideoFilterSetting : Object {
    public enum SettingType {
        BOOL,
        INT,
        FLOAT,
        ENUM;

        public VideoFilterUniform.ValueType get_uniform_type () {
            switch (this) {
                case BOOL:
                    return VideoFilterUniform.ValueType.BOOL;
                case INT:
                    return VideoFilterUniform.ValueType.INT;
                case FLOAT:
                    return VideoFilterUniform.ValueType.FLOAT;
                case ENUM:
                    return VideoFilterUniform.ValueType.INT;
                default:
                    assert_not_reached ();
            }
        }

        public static SettingType? from_string (string str) {
            if (str == "bool")
                return BOOL;

            if (str == "int")
                return INT;

            if (str == "float")
                return FLOAT;

            if (str == "enum")
                return ENUM;

            return null;
        }
    }

    public SettingType setting_type { get; construct; }
    public string uniform { get; construct; }
    public string name { get; construct; }
    public string description { get; construct; }
    public bool starts_section { get; construct; }
    public string? section_title { get; construct; }

    public abstract VideoFilterUniform get_default ();
}

internal class Highscore.VideoFilterSettingBool : VideoFilterSetting {
    public bool default_value { get; construct; }

    public VideoFilterSettingBool (
        string uniform,
        string name,
        string description,
        bool starts_section,
        string? section_title,
        bool default_value
    ) {
        Object (
            setting_type: SettingType.BOOL,
            uniform: uniform,
            name: name,
            description: description,
            starts_section: starts_section,
            section_title: section_title,
            default_value: default_value
        );
    }

    public override VideoFilterUniform get_default () {
        return new VideoFilterUniform.bool (uniform, default_value);
    }
}

internal abstract class Highscore.VideoFilterSettingNumeric : VideoFilterSetting {
    public enum Presentation {
        SLIDER,
        SPIN_BUTTON;

        public string to_string () {
            switch (this) {
                case SLIDER:
                    return "slider";
                case SPIN_BUTTON:
                    return "spin-button";
                default:
                    assert_not_reached ();
            }
        }

        public static Presentation? from_string (string value) {
            if (value == "slider")
                return SLIDER;

            if (value == "spin-button")
                return SPIN_BUTTON;

            return null;
        }
    }

    public Presentation presentation { get; construct; }
}

internal class Highscore.VideoFilterSettingInt : VideoFilterSettingNumeric {
    public int default_value { get; construct; }
    public int minimum { get; construct; }
    public int maximum { get; construct; }
    public int step { get; construct; }

    public VideoFilterSettingInt (
        string uniform,
        string name,
        string description,
        bool starts_section,
        string? section_title,
        VideoFilterSettingNumeric.Presentation presentation,
        int default_value,
        int minimum,
        int maximum,
        int step
    ) {
        Object (
            setting_type: SettingType.INT,
            uniform: uniform,
            name: name,
            description: description,
            starts_section: starts_section,
            section_title: section_title,
            presentation: presentation,
            default_value: default_value,
            minimum: minimum,
            maximum: maximum,
            step: step
        );
    }

    public override VideoFilterUniform get_default () {
        return new VideoFilterUniform.int (uniform, default_value);
    }
}

internal class Highscore.VideoFilterSettingFloat : VideoFilterSettingNumeric {
    public float default_value { get; construct; }
    public float minimum { get; construct; }
    public float maximum { get; construct; }
    public float step { get; construct; }

    public VideoFilterSettingFloat (
        string uniform,
        string name,
        string description,
        bool starts_section,
        string? section_title,
        VideoFilterSettingNumeric.Presentation presentation,
        float default_value,
        float minimum,
        float maximum,
        float step
    ) {
        Object (
            setting_type: SettingType.FLOAT,
            uniform: uniform,
            name: name,
            description: description,
            starts_section: starts_section,
            section_title: section_title,
            presentation: presentation,
            default_value: default_value,
            minimum: minimum,
            maximum: maximum,
            step: step
        );
    }

    public override VideoFilterUniform get_default () {
        return new VideoFilterUniform.float (uniform, default_value);
    }
}

internal class Highscore.VideoFilterSettingEnum : VideoFilterSetting {
    public int default_value { get; construct; }
    public string[] values { get; construct; }
    public string[] value_names { get; construct; }

    public VideoFilterSettingEnum (
        string uniform,
        string name,
        string description,
        bool starts_section,
        string? section_title,
        int default_value,
        string[] values,
        string[] value_names
    ) {
        Object (
            setting_type: SettingType.ENUM,
            uniform: uniform,
            name: name,
            description: description,
            starts_section: starts_section,
            section_title: section_title,
            default_value: default_value,
            values: values,
            value_names: value_names
        );
    }

    public int find_value_index (string value) {
        for (int i = 0; i < values.length; i++) {
            if (values[i] == value)
                return i;
        }

        return -1;
    }

    public override VideoFilterUniform get_default () {
        return new VideoFilterUniform.int (uniform, default_value);
    }
}
