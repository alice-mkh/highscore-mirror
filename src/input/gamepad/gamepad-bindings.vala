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

        public static uint hash (Binding? binding) {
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

        public static bool equal (Binding? a, Binding? b) {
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

            return 0;
        }

        public static Binding for_dpad () {
            return {
                type: DPAD,
                button: null,
                trigger: null,
                stick: null,
                direction: null
            };
        }

        public static Binding for_button (Gamepad.Button button) {
            return {
                type: BUTTON,
                button: button,
                trigger: null,
                stick: null,
                direction: null
            };
        }

        public static Binding for_trigger (Gamepad.Trigger trigger) {
            return {
                type: TRIGGER,
                button: null,
                trigger: trigger,
                stick: null,
                direction: null
            };
        }

        public static Binding for_stick (Gamepad.Stick stick, InputDirection? dir) {
            return {
                type: STICK,
                button: null,
                trigger: null,
                stick: stick,
                direction: dir
            };
        }
    }

    private struct Action {
        string control;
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

    private HashTable<Binding?, Action?> bindings;
    private Layer[] layers;
    private HashTable<string, GenericSet<Binding?>?> control_to_bindings;

    construct {
        bindings = new HashTable<Binding?, Action?> (Binding.hash, Binding.equal);
        layers = {};
        control_to_bindings = new HashTable<string, GenericSet<Binding?>?> (
            str_hash, str_equal
        );
    }

    public bool has_binding (Binding binding) {
        return binding in bindings;
    }

    public void bind (Binding binding, string control) requires (!has_binding (binding)) {
        assert ((binding.type == BUTTON) == (binding.button != null));
        assert ((binding.type == TRIGGER) == (binding.trigger != null));
        assert ((binding.type == STICK) == (binding.stick != null));

        Action action = { control };

        if (!(control in control_to_bindings)) {
            control_to_bindings[control] = new GenericSet<Binding?> (
                Binding.hash, Binding.equal
            );
        }

        bindings[binding] = action;
        control_to_bindings[control].add (binding);
    }

    public void bind_button (Gamepad.Button button, string control) {
        bind (Binding.for_button (button), control);
    }

    public void bind_dpad (string control) {
        bind (Binding.for_dpad (), control);
    }

    public void bind_trigger (Gamepad.Trigger trigger, string control) {
        bind (Binding.for_trigger (trigger), control);
    }

    public void bind_stick (Gamepad.Stick stick, InputDirection? dir, string control) {
        bind (Binding.for_stick (stick, dir), control);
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

    public void clear_layers () { // TODO make it remove_layer()
        layers = {};
    }

    public Binding?[] list_bindings () {
        Binding?[] ret = {};

        foreach (var binding in bindings.get_keys ())
            ret += binding;

        qsort_with_data<Binding?> (ret, sizeof (Binding?), Binding.compare);

        return ret;
    }

    public Layer[] list_layers () {
        return layers;
    }

    public string? get_control (Binding binding) {
        return bindings[binding]?.control;
    }

    public string? get_binding_for_dpad () {
        var binding = Binding.for_dpad ();
        var action = bindings[binding];

        return action?.control;
    }

    public string? get_binding_for_button (Gamepad.Button button) {
        var binding = Binding.for_button (button);
        var action = bindings[binding];

        return action?.control;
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
        var binding = Binding.for_trigger (trigger);
        var action = bindings[binding];

        return action?.control;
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

    public string? get_binding_for_stick (Gamepad.Stick stick, InputDirection? dir) {
        var binding = Binding.for_stick (stick, dir);
        var action = bindings[binding];

        return action?.control;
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
