// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadBindings : Object {
    public struct ButtonBinding {
        Gamepad.Button button;
        string control;
    }

    public struct TriggerBinding {
        Gamepad.Trigger trigger;
        string control;
    }

    public struct StickBinding {
        Gamepad.Stick stick;
        string control;
    }

    public struct Layer {
        Gamepad.Button? button;
        Gamepad.Trigger? trigger;
        string name;
        GamepadBindings bindings;
    }

    private ButtonBinding[] button_bindings;
    private TriggerBinding[] trigger_bindings;
    private StickBinding[] stick_bindings;
    private Layer[] layers;

    construct {
        button_bindings = {};
        trigger_bindings = {};
        stick_bindings = {};
        layers = {};
    }

    public void bind_button (Gamepad.Button button, string control) {
        ButtonBinding binding = { button, control };

        button_bindings += binding;
    }

    public void bind_dpad (string dpad) {
        bind_button (UP,    @"$dpad:up");
        bind_button (DOWN,  @"$dpad:down");
        bind_button (LEFT,  @"$dpad:left");
        bind_button (RIGHT, @"$dpad:right");
    }

    public void bind_trigger (Gamepad.Trigger trigger, string control) {
        TriggerBinding binding = { trigger, control };

        trigger_bindings += binding;
    }

    public void bind_stick (Gamepad.Stick stick, string control) {
        StickBinding binding = { stick, control };

        stick_bindings += binding;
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
        Layer layer = { button, null, name, bindings };

        layers += layer;
    }

    public void add_layer_for_trigger (Gamepad.Trigger trigger, string name, GamepadBindings bindings) {
        Layer layer = { null, trigger, name, bindings };

        layers += layer;
    }

    public ButtonBinding[] list_button_bindings () {
        return button_bindings;
    }

    public TriggerBinding[] list_trigger_bindings () {
        return trigger_bindings;
    }

    public StickBinding[] list_stick_bindings () {
        return stick_bindings;
    }

    public Layer[] list_layers () {
        return layers;
    }

    public string? get_binding_for_dpad () {
        string? up = null, down = null, left = null, right = null;

        foreach (var binding in button_bindings) {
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
        foreach (var binding in button_bindings) {
            if (binding.button == button)
                return binding.control;
        }

        return null;
    }

    public GamepadBindings? get_layer_for_button (Gamepad.Button button) {
        foreach (var layer in layers) {
            if (layer.button == button)
                return layer.bindings;
        }

        return null;
    }

    public string? get_layer_name_for_button (Gamepad.Button button) {
        foreach (var layer in layers) {
            if (layer.button == button)
                return layer.name;
        }

        return null;
    }

    public string? get_binding_for_trigger (Gamepad.Trigger trigger) {
        foreach (var binding in trigger_bindings) {
            if (binding.trigger == trigger)
                return binding.control;
        }

        return null;
    }

    public GamepadBindings? get_layer_for_trigger (Gamepad.Trigger trigger) {
        foreach (var layer in layers) {
            if (layer.trigger == trigger)
                return layer.bindings;
        }

        return null;
    }

    public string? get_layer_name_for_trigger (Gamepad.Trigger trigger) {
        foreach (var layer in layers) {
            if (layer.trigger == trigger)
                return layer.name;
        }

        return null;
    }

    public string? get_binding_for_stick (Gamepad.Stick stick) {
        foreach (var binding in stick_bindings) {
            if (binding.stick == stick)
                return binding.control;
        }

        return null;
    }

    public bool has_binding_for_control (string control) {
        if (control == "dpad")
            return get_binding_for_dpad () != null;

        foreach (var binding in button_bindings) {
            if (binding.button == UP || binding.button == DOWN ||
                binding.button == LEFT || binding.button == RIGHT) {
                if (get_binding_for_dpad () != null)
                    return false;

                if (binding.button.get_id () == control)
                    return true;
            }

            if (binding.button.get_id () == control)
                return true;
        }

        foreach (var binding in trigger_bindings) {
            if (binding.trigger.get_id () == control)
                return true;
        }

        foreach (var binding in stick_bindings) {
            if (!control.has_prefix (binding.stick.get_id ()))
                continue;

            bool has_separate_bindings = binding.control.split ("|").length == 4;

            return (control.contains (":")) == has_separate_bindings;
        }

        return false;
    }
}
