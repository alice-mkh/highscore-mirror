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
        string control;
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

    construct {
        bindings = {};
        layers = {};
    }

    public void bind_button (Gamepad.Button button, string control) {
        Binding binding = {
            type: BUTTON,
            button: button,
            trigger: null,
            stick: null,
            control: control
        };

        bindings += binding;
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
            control: control
        };

        bindings += binding;
    }

    public void bind_stick (Gamepad.Stick stick, string control) {
        Binding binding = {
            type: STICK,
            button: null,
            trigger: null,
            stick: stick,
            control: control
        };

        bindings += binding;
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

    public bool has_binding_for_control (string control) {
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
}
