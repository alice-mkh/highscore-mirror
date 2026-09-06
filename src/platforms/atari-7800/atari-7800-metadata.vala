// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.Atari7800.Metadata : Object, GameMetadata {
    public Hs.Atari7800Controller left_controller { get; set; }
    public Hs.Atari7800Controller right_controller { get; set; }

    public Metadata (Hs.Atari7800Controller left, Hs.Atari7800Controller right) {
        Object (left_controller: left, right_controller: right);
    }

    public Metadata.empty () {}

    protected VariantType serialize_type () {
        return new VariantType.tuple ({
            VariantType.STRING,
            VariantType.STRING
        });
    }

    protected Variant serialize () {
        return new Variant.tuple ({
            Controller.to_string (left_controller),
            Controller.to_string (right_controller)
        });
    }

    protected void deserialize (Variant variant) {
        left_controller  = Controller.from_string (
            variant.get_child_value (0).get_string ()
        );

        right_controller = Controller.from_string (
            variant.get_child_value (1).get_string ()
        );
    }

    public Hs.Atari7800Controller[] get_controllers () {
        return { left_controller, right_controller };
    }
}
