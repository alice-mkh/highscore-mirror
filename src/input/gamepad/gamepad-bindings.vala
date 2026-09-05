// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadBindings : Object {
    private struct Action {
        string control;
    }

    public struct Layer {
        GamepadBinding? binding;
        string name;
        GamepadBindings bindings;
    }

    private HashTable<GamepadBinding?, Action?> bindings;
    private Layer[] layers;
    private HashTable<string, GenericSet<GamepadBinding?>?> control_to_bindings;

    construct {
        bindings = new HashTable<GamepadBinding?, Action?> (
            GamepadBinding.hash, GamepadBinding.equal
        );
        layers = {};
        control_to_bindings = new HashTable<string, GenericSet<GamepadBinding?>?> (
            str_hash, str_equal
        );
    }

    public bool has_binding (GamepadBinding binding) {
        return binding in bindings;
    }

    public void bind (GamepadBinding binding, string control) requires (!has_binding (binding)) {
        assert ((binding.type == BUTTON) == (binding.button != null));
        assert ((binding.type == TRIGGER) == (binding.trigger != null));
        assert ((binding.type == STICK) == (binding.stick != null));

        Action action = { control };

        if (!(control in control_to_bindings)) {
            control_to_bindings[control] = new GenericSet<GamepadBinding?> (
                GamepadBinding.hash, GamepadBinding.equal
            );
        }

        bindings[binding] = action;
        control_to_bindings[control].add (binding);
    }

    public void add_layer (GamepadBinding? binding, string name, GamepadBindings bindings) {
        if (binding != null)
            assert (binding.type == BUTTON || binding.type == TRIGGER);

        Layer layer = { binding, name, bindings };

        layers += layer;
    }

    public void clear_layers () { // TODO make it remove_layer()
        layers = {};
    }

    public GamepadBinding[] list_bindings () {
        var keys = bindings.get_keys ();
        keys.sort (GamepadBinding.compare);

        GamepadBinding[] ret = {};

        foreach (var binding in keys)
            ret += binding;

        return ret;
    }

    public Layer[] list_layers () {
        return layers;
    }

    public string? get_control (GamepadBinding binding) {
        return bindings[binding]?.control;
    }

    public string? get_binding_for_dpad () {
        var binding = GamepadBinding.for_dpad ();
        var action = bindings[binding];

        return action?.control;
    }

    public string? get_binding_for_button (Gamepad.Button button) {
        var binding = GamepadBinding.for_button (button);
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
        var binding = GamepadBinding.for_trigger (trigger);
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
        var binding = GamepadBinding.for_stick (stick, dir);
        var action = bindings[binding];

        return action?.control;
    }

    public GamepadBinding[] get_bindings_for_control (string control, string? qualifier = null) {
        var qualified_control = control;

        if (qualifier != null)
            qualified_control = @"$control:$qualifier";

        GamepadBinding[] ret = {};

        if (qualified_control in control_to_bindings) {
            var values = control_to_bindings[qualified_control].get_values ();

            if (values != null) {
                values.sort (GamepadBinding.compare);

                foreach (var key in values)
                    ret += key;
            }
        }

        if (qualifier != null && control in control_to_bindings) {
            var values = control_to_bindings[control].get_values ();

            if (values != null) {
                values.sort (GamepadBinding.compare);

                foreach (var key in values)
                    ret += key;
            }
        }

        return ret;
    }
}
