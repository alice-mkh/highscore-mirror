// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadBindings : Object {
    public enum BindingType {
        DPAD,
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
                case DPAD:
                    return 0;
                case BUTTON:
                    return 0xF + (int) (!) binding.button;
                case TRIGGER:
                    return 0xFFF + (int) (!) binding.trigger;
                case STICK:
                    if (binding.direction != null)
                        return 0xFFFF + (int) (!) binding.stick * 10 + (int) (!) binding.direction;
                    else
                        return 0xFFFF + (int) (!) binding.stick * 10 + 5;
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

        public static int compare (Binding? a, Binding? b) {
            if (a == null && b == null)
                return 0;
            if (a == null)
                return -1;
            if (b == null)
                return 1;

            if (a.type < b.type)
                return -1;
            if (a.type > b.type)
                return 1;

            switch (a.type) {
                case DPAD:
                    break;
                case BUTTON:
                    if (a.button < b.button)
                        return -1;
                    if (a.button > b.button)
                        return 1;
                    break;
                case TRIGGER:
                    if (a.trigger < b.trigger)
                        return -1;
                    if (a.trigger > b.trigger)
                        return 1;
                    break;
                case STICK:
                    if (a.stick < b.stick)
                        return -1;
                    if (a.stick > b.stick)
                        return 1;
                    if (a.direction != null && b.direction != null) {
                        var a_dir = (!) a.direction;
                        var b_dir = (!) b.direction;

                        if (a_dir < b_dir)
                            return -1;
                        if (a_dir > b_dir)
                            return 1;
                    }
                    break;
                default:
                    assert_not_reached ();
            }

            return strcmp (a.control, b.control);
        }

        public static Binding for_dpad (string control) {
            return {
                type: DPAD,
                button: null,
                trigger: null,
                stick: null,
                direction: null,
                control: control
            };
        }

        public static Binding for_button (Gamepad.Button button, string control) {
            return {
                type: BUTTON,
                button: button,
                trigger: null,
                stick: null,
                direction: null,
                control: control
            };
        }

        public static Binding for_trigger (Gamepad.Trigger trigger, string control) {
            return {
                type: TRIGGER,
                button: null,
                trigger: trigger,
                stick: null,
                direction: null,
                control: control
            };
        }

        public static Binding for_stick (Gamepad.Stick stick, InputDirection? dir, string control) {
            return {
                type: STICK,
                button: null,
                trigger: null,
                stick: stick,
                direction: dir,
                control: control
            };
        }
    }

    public struct LayerBinding {
        BindingType type;
        Gamepad.Button? button;
        Gamepad.Trigger? trigger;

        public static LayerBinding for_button (Gamepad.Button button) {
            return {
                type: BUTTON,
                button: button,
                trigger: null
            };
        }

        public static LayerBinding for_trigger (Gamepad.Trigger trigger) {
            return {
                type: TRIGGER,
                button: null,
                trigger: trigger
            };
        }
    }

    public struct Layer {
        LayerBinding? binding;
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

    public void add_binding (Binding binding) {
        assert ((binding.type == BUTTON) == (binding.button != null));
        assert ((binding.type == TRIGGER) == (binding.trigger != null));
        assert ((binding.type == STICK) == (binding.stick != null));

        bindings += binding;

        var parts = binding.control.split ("|");

        if (parts.length == 4) {
            for (int i = 0; i < 4; i++) {
                var binding2 = Binding.for_stick (
                    binding.stick, (InputDirection) i, parts[i]
                );
                add_reverse_binding (binding2);
            }
        } else {
            add_reverse_binding (binding);
        }
    }

    public void bind_button (Gamepad.Button button, string control) {
        add_binding (Binding.for_button (button, control));
    }

    public void bind_dpad (string control) {
        add_binding (Binding.for_dpad (control));
    }

    public void bind_trigger (Gamepad.Trigger trigger, string control) {
        add_binding (Binding.for_trigger (trigger, control));
    }

    public void bind_stick (Gamepad.Stick stick, string control) {
        add_binding (Binding.for_stick (stick, null, control));
    }

    public void bind_stick_for_direction (Gamepad.Stick stick, InputDirection dir, string control) {
        add_binding (Binding.for_stick (stick, dir, control));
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
            binding: LayerBinding.for_button (button),
            name: name,
            bindings: bindings
        };

        layers += layer;
    }

    public void add_layer_for_trigger (Gamepad.Trigger trigger, string name, GamepadBindings bindings) {
        Layer layer = {
            binding: LayerBinding.for_trigger (trigger),
            name: name,
            bindings: bindings
        };

        layers += layer;
    }

    public void add_unbound_layer (string name, GamepadBindings bindings) {
        Layer layer = {
            binding: null,
            name: name,
            bindings: bindings
        };

        layers += layer;
    }

    public void clear_layers () {
        layers = {};
    }

    public Binding[] list_bindings () {
        return bindings;
    }

    public Layer[] list_layers () {
        return layers;
    }

    public string? get_binding_for_dpad () {
        foreach (var binding in bindings) {
            if (binding.type == DPAD)
                return binding.control;
        }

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
            if (layer.binding == null)
                continue;

            if (layer.binding.type == BUTTON && layer.binding.button == button)
                return layer.bindings;
        }

        return null;
    }

    public string? get_layer_name_for_button (Gamepad.Button button) {
        foreach (var layer in layers) {
            if (layer.binding == null)
                continue;

            if (layer.binding.type == BUTTON && layer.binding.button == button)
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
            if (layer.binding == null)
                continue;

            if (layer.binding.type == TRIGGER && layer.binding.trigger == trigger)
                return layer.bindings;
        }

        return null;
    }

    public string? get_layer_name_for_trigger (Gamepad.Trigger trigger) {
        foreach (var layer in layers) {
            if (layer.binding == null)
                continue;

            if (layer.binding.type == TRIGGER && layer.binding.trigger == trigger)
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

        if (!(qualified_control in control_to_bindings))
            return ret;

        var values = control_to_bindings[qualified_control].get_values ();

        if (values != null) {
            values.sort (Binding.compare);

            foreach (var key in values)
                ret += key;
        }

        return ret;
    }
}
