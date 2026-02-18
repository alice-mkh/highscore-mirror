// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadBindings : Object {
    public enum BindingType {
        BUTTON,
        TRIGGER,
        STICK;
    }

    public struct Binding {
        BindingType type;
        Gamepad.Button? button;
        Gamepad.Trigger? trigger;
        Gamepad.Stick? stick;
        InputDirection? direction;
        string control;

        public static uint input_hash (Binding? binding) {
            if (binding == null)
                return -1;

            switch (binding.type) {
                case BUTTON:
                    return (int) (!) binding.button * 0xFFF;
                case TRIGGER:
                    return (int) (!) binding.trigger * 0xFF;
                case STICK:
                    if (binding.direction != null)
                        return (int) (!) binding.stick + (int) (!) binding.direction * 0xF;
                    else
                        return (int) (!) binding.stick;
                default:
                    assert_not_reached ();
            }
        }

        public static bool input_equal (Binding? a, Binding? b) {
            if (a == null || b == null)
                return a == b;

            return a.type == b.type &&
                   a.button == b.button &&
                   a.trigger == b.trigger &&
                   a.stick == b.stick &&
                   a.direction == b.direction;
        }
    }

    public struct Layer {
        BindingType type;
        Gamepad.Button? button;
        Gamepad.Trigger? trigger;
        string name;
        GamepadBindings bindings;
    }

    private Binding[] bindings;
    private Layer[] layers;
    private HashTable<string, GenericSet<Binding?>?> control_to_bindings;

    construct {
        bindings = {};
        layers = {};
        control_to_bindings = new HashTable<string, GenericSet<Binding?>?> (
            str_hash, str_equal
        );
    }

    private void add_reverse_binding (Binding binding) {
        if (!(binding.control in control_to_bindings)) {
            control_to_bindings[binding.control] = new GenericSet<Binding?> (
                Binding.input_hash, Binding.input_equal
            );
        }

        control_to_bindings[binding.control].add (binding);
    }

    private void add_binding (Binding binding) {
        assert ((binding.type == BUTTON) == (binding.button != null));
        assert ((binding.type == TRIGGER) == (binding.trigger != null));
        assert ((binding.type == STICK) == (binding.stick != null));

        bindings += binding;

        var parts = binding.control.split ("|");

        if (parts.length == 4) {
            for (int i = 0; i < 4; i++) {
                var binding2 = binding;
                binding2.control = parts[i];
                binding2.direction = (InputDirection) i;
                add_reverse_binding (binding2);
            }
        } else {
            add_reverse_binding (binding);
        }
    }

    public void bind_button (Gamepad.Button button, string control) {
        Binding binding = {
            type: BUTTON,
            button: button,
            trigger: null,
            stick: null,
            direction: null,
            control: control
        };

        add_binding (binding);
    }

    public void bind_dpad (string dpad) {
        bind_button (UP,    @"$dpad:up");
        bind_button (DOWN,  @"$dpad:down");
        bind_button (LEFT,  @"$dpad:left");
        bind_button (RIGHT, @"$dpad:right");
    }

    public void bind_trigger (Gamepad.Trigger trigger, string control) {
        Binding binding = {
            type: TRIGGER,
            button: null,
            trigger: trigger,
            stick: null,
            direction: null,
            control: control
        };

        add_binding (binding);
    }

    public void bind_stick (Gamepad.Stick stick, string control) {
        Binding binding = {
            type: STICK,
            button: null,
            trigger: null,
            stick: stick,
            direction: null,
            control: control
        };

        add_binding (binding);
    }

    public void bind_stick_to_buttons (
        Gamepad.Stick stick,
        string? up,
        string? down,
        string? left,
        string? right
    ) {
        string dest = "%s|%s|%s|%s".printf (
            up ?? "",
            down ?? "",
            left ?? "",
            right ?? ""
        );

        bind_stick (stick, dest);
    }

    public void add_layer_for_button (Gamepad.Button button, string name, GamepadBindings bindings) {
        Layer layer = {
            type: BUTTON,
            button: button,
            trigger: null,
            name: name,
            bindings: bindings
        };

        layers += layer;
    }

    public void add_layer_for_trigger (Gamepad.Trigger trigger, string name, GamepadBindings bindings) {
        Layer layer = {
            type: TRIGGER,
            button: null,
            trigger: trigger,
            name: name,
            bindings: bindings
        };

        layers += layer;
    }

    public Binding[] list_bindings () {
        return bindings;
    }

    public Layer[] list_layers () {
        return layers;
    }

    public string? get_binding_for_dpad () {
        string? up = null, down = null, left = null, right = null;

        foreach (var binding in bindings) {
            if (binding.type != BUTTON)
                continue;

            if (binding.button == UP) {
                up = binding.control;
                continue;
            }
            if (binding.button == DOWN) {
                down = binding.control;
                continue;
            }
            if (binding.button == LEFT) {
                left = binding.control;
                continue;
            }
            if (binding.button == RIGHT) {
                right = binding.control;
                continue;
            }
        }

        if (up == null || down == null || left == null || right == null)
            return null;

        up = up.split (":", 2)[0];
        down = down.split (":", 2)[0];
        left = left.split (":", 2)[0];
        right = right.split (":", 2)[0];

        if (up == down && down == left && left == right)
            return up;

        return null;
    }

    public string? get_binding_for_button (Gamepad.Button button) {
        foreach (var binding in bindings) {
            if (binding.type == BUTTON && binding.button == button)
                return binding.control;
        }

        return null;
    }

    public GamepadBindings? get_layer_for_button (Gamepad.Button button) {
        foreach (var layer in layers) {
            if (layer.type == BUTTON && layer.button == button)
                return layer.bindings;
        }

        return null;
    }

    public string? get_layer_name_for_button (Gamepad.Button button) {
        foreach (var layer in layers) {
            if (layer.type == BUTTON && layer.button == button)
                return layer.name;
        }

        return null;
    }

    public string? get_binding_for_trigger (Gamepad.Trigger trigger) {
        foreach (var binding in bindings) {
            if (binding.type == TRIGGER && binding.trigger == trigger)
                return binding.control;
        }

        return null;
    }

    public GamepadBindings? get_layer_for_trigger (Gamepad.Trigger trigger) {
        foreach (var layer in layers) {
            if (layer.type == TRIGGER && layer.trigger == trigger)
                return layer.bindings;
        }

        return null;
    }

    public string? get_layer_name_for_trigger (Gamepad.Trigger trigger) {
        foreach (var layer in layers) {
            if (layer.type == TRIGGER && layer.trigger == trigger)
                return layer.name;
        }

        return null;
    }

    public string? get_binding_for_stick (Gamepad.Stick stick) {
        foreach (var binding in bindings) {
            if (binding.type == STICK && binding.stick == stick)
                return binding.control;
        }

        return null;
    }

    public bool has_binding_for_physical_control (string control) {
        if (control == "dpad")
            return get_binding_for_dpad () != null;

        foreach (var binding in bindings) {
            if (binding.type == BUTTON) {
                if (binding.button == UP || binding.button == DOWN ||
                    binding.button == LEFT || binding.button == RIGHT) {
                    if (get_binding_for_dpad () != null)
                        return false;

                    if (binding.button.get_id () == control)
                        return true;
                }

                if (binding.button.get_id () == control)
                    return true;
            } else if (binding.type == TRIGGER) {
                if (binding.trigger.get_id () == control)
                    return true;
            } else if (binding.type == STICK) {
                if (!control.has_prefix (binding.stick.get_id ()))
                    continue;

                bool has_separate_bindings = binding.control.split ("|").length == 4;

                return (":" in control) == has_separate_bindings;
            }
        }

        return false;
    }

    public Binding[] get_bindings_for_control (string control, string? qualifier = null) {
        var qualified_control = control;

        if (qualifier != null)
            qualified_control = @"$control:$qualifier";

        Binding[] ret = {};

        List<weak Binding?>? values = null;

        if (qualified_control in control_to_bindings)
            values = control_to_bindings[qualified_control].get_values ();
        else if (control in control_to_bindings)
            values = control_to_bindings[control].get_values ();

        if (values != null) {
            values.sort ((a, b) => {
                return (int) Binding.input_hash (a) - (int) Binding.input_hash (b);
            });

            foreach (var key in values)
                ret += key;
        }

        return ret;
    }
}
