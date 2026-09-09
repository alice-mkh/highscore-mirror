// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadBindings : Object {
    private struct Action {
        string control;
        string layer;
    }

    public struct Layer {
        GamepadBinding? binding;
        string id;
        string name;
        GamepadBindings bindings;
    }

    private HashTable<GamepadBinding?, Action?> bindings;
    private HashTable<string, GenericSet<GamepadBinding?>?> control_to_bindings;

    private List<string> layer_ids;
    private HashTable<string, Layer?> layers;

    construct {
        bindings = new HashTable<GamepadBinding?, Action?> (
            GamepadBinding.hash, GamepadBinding.equal
        );

        control_to_bindings = new HashTable<string, GenericSet<GamepadBinding?>?> (
            str_hash, str_equal
        );

        layer_ids = new List<string> ();
        layers = new HashTable<string, Layer?> (str_hash, str_equal);
    }

    public bool has_binding (GamepadBinding binding) {
        return binding in bindings;
    }

    public void unbind (GamepadBinding binding) requires (has_binding (binding)) {
        var action = bindings[binding];

        bindings.remove (binding);

        if (action.control != null) {
            control_to_bindings[action.control].remove (binding);

            if (control_to_bindings[action.control].length == 0)
                control_to_bindings.remove (action.control);
        } else if (action.layer != null) {
            set_layer_binding (action.layer, null);
        }
    }

    public void bind (
        GamepadBinding binding,
        string control
    ) requires (!has_binding (binding)) {
        assert ((binding.type == BUTTON) == (binding.button != null));
        assert ((binding.type == TRIGGER) == (binding.trigger != null));
        assert ((binding.type == STICK) == (binding.stick != null));

        Action action = { control, null };

        if (!(control in control_to_bindings)) {
            control_to_bindings[control] = new GenericSet<GamepadBinding?> (
                GamepadBinding.hash, GamepadBinding.equal
            );
        }

        bindings[binding] = action;
        control_to_bindings[control].add (binding);
    }

    public void add_layer (
        GamepadBinding? binding,
        string id,
        string name,
        GamepadBindings bindings
    ) requires (!has_layer (id)) {
        if (binding != null)
            assert (binding.type == BUTTON || binding.type == TRIGGER);

        Layer layer = { binding, id, name, bindings };

        layer_ids.append (id);
        layers[id] = layer;

        if (binding != null) {
            Action action = { null, id };

            this.bindings[binding] = action;
        }
    }

    public bool has_layer (string id) {
        return id in layers;
    }

    public void remove_layer (string id) requires (has_layer (id)) {
        unowned var link = layer_ids.find_custom (id, strcmp);
        layer_ids.remove_link (link);
        layers.remove (id);
    }

    public void set_layer_name (string id, string name) requires (has_layer (id)) {
        var layer = layers[id];
        Layer new_layer = { layer.binding, layer.id, name, layer.bindings };

        layers[id] = new_layer;
    }

    public void set_layer_binding (string id, GamepadBinding? binding) requires (has_layer (id)) {
        if (binding != null)
            assert (binding.type == BUTTON || binding.type == TRIGGER);

        var layer = layers[id];

        if (layer.binding != null && has_binding (layer.binding))
            unbind (layer.binding);

        Layer new_layer = { binding, layer.id, layer.name, layer.bindings };

        layers[id] = new_layer;

        if (binding != null) {
            Action action = { null, id };

            this.bindings[binding] = action;
        }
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
        Layer[] ret = {};

        foreach (var id in layer_ids)
            ret += layers[id];

        return ret;
    }

    public string? get_control (GamepadBinding binding) {
        return bindings[binding]?.control;
    }

    public string? get_layer (GamepadBinding binding) {
        return bindings[binding]?.layer;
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
        var binding = GamepadBinding.for_button (button);
        var action = bindings[binding];

        var id = action?.layer;
        if (id == null)
            return null;

        return layers[id].bindings;
    }

    public string? get_layer_name_for_button (Gamepad.Button button) {
        var binding = GamepadBinding.for_button (button);
        var action = bindings[binding];

        var id = action?.layer;
        if (id == null)
            return null;

        return layers[id].name;
    }

    public string? get_binding_for_trigger (Gamepad.Trigger trigger) {
        var binding = GamepadBinding.for_trigger (trigger);
        var action = bindings[binding];

        return action?.control;
    }

    public GamepadBindings? get_layer_for_trigger (Gamepad.Trigger trigger) {
        var binding = GamepadBinding.for_trigger (trigger);
        var action = bindings[binding];

        var id = action?.layer;
        if (id == null)
            return null;

        return layers[id].bindings;
    }

    public string? get_layer_name_for_trigger (Gamepad.Trigger trigger) {
        var binding = GamepadBinding.for_trigger (trigger);
        var action = bindings[binding];

        var id = action?.layer;
        if (id == null)
            return null;

        return layers[id].name;
    }

    public string? get_binding_for_stick (Gamepad.Stick stick, InputDirection? dir) {
        var binding = GamepadBinding.for_stick (stick, dir);
        var action = bindings[binding];

        return action?.control;
    }

    public GamepadBinding[] get_bindings_for_control (string control, string? qualifier, bool qualifier_only) {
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

        if (!qualifier_only && qualifier != null && control in control_to_bindings) {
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
