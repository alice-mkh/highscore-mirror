// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PlayerInputHandler {
    public const double TRIGGER_THRESHOLD = 0.8;

    private unowned InputHandler input_handler;
    private unowned Runner runner;
    private PlatformControllerSet controller_set;
    private string controller_type;

    public uint player { get; private set; }
    public bool enable_keyboard { get; private set; }
    public bool enable_pointer { get; private set; }
    public bool enable_touch { get; private set; }
    public Gamepad? gamepad { get; private set; }
    public GamepadType? gamepad_type { get; private set; }

    public bool supports_rumble { get; private set; }
    public double rumble_strong { get; private set; }
    public double rumble_weak { get; private set; }

    public bool uses_pointer { get; private set; }

    private class StickData {
        public ControlHandler? handler;
        public ControlHandler? direction_handlers[InputDirection.N_DIRECTIONS];

        public string to_string () {
            if (handler != null)
                return handler.get_id ();

            string ids[InputDirection.N_DIRECTIONS];

            for (int i = 0; i < InputDirection.N_DIRECTIONS; i++) {
                var handler = direction_handlers[i];

                if (handler != null)
                    ids[i] = direction_handlers[i].get_id ();
                else
                    ids[i] = "";
            }

            return string.joinv ("|", ids);
        }
    }

    private class LayerData {
        public Gamepad.Button? button;
        public Gamepad.Trigger? trigger;
        public int index;
        public bool active;

        public GenericSet<Gamepad.Button> buttons_held;
        public GenericSet<Gamepad.Trigger> triggers_held;

        public HashTable<Gamepad.Button, ControlHandler> button_handlers;
        public HashTable<Gamepad.Trigger, ControlHandler> trigger_handlers;
        public HashTable<Gamepad.Stick, StickData> stick_data;

        public LayerData (int index, Gamepad.Button? button, Gamepad.Trigger? trigger) {
            this.index = index;
            this.button = button;
            this.trigger = trigger;

            buttons_held = new GenericSet<Gamepad.Button> (direct_hash, direct_equal);
            triggers_held = new GenericSet<Gamepad.Trigger> (direct_hash, direct_equal);

            button_handlers = new HashTable<Gamepad.Button, ControlHandler> (direct_hash, direct_equal);
            trigger_handlers = new HashTable<Gamepad.Trigger, ControlHandler> (direct_hash, direct_equal);
            stick_data = new HashTable<Gamepad.Stick, StickData> (direct_hash, direct_equal);
        }
    }

    private HashTable<Control, ControlHandler> control_handlers;
    private HashTable<Keyboard.Key, ControlHandler> key_handlers;
    private HashTable<int, ControlHandler> pointer_handlers;
    private HashTable<string, ControlHandler> touch_handlers;
    private LayerData[] layers;
    private int active_screen;

    public PlayerInputHandler (
        InputHandler input_handler,
        PlatformControllerSet controller_set,
        string controller_type,
        uint player,
        bool enable_keyboard,
        bool enable_pointer,
        bool enable_touch,
        Gamepad? gamepad
    ) {
        this.input_handler = input_handler;
        this.runner = input_handler.runner;
        this.controller_set = controller_set;
        this.player = player;
        this.controller_type = controller_type;

        this.enable_keyboard = enable_keyboard;
        this.enable_pointer = enable_pointer;
        this.enable_touch = enable_touch;
        this.gamepad = gamepad;

        if (gamepad != null)
            gamepad_type = gamepad.gamepad_type;

        this.active_screen = -1;

        if (gamepad != null)
            supports_rumble = gamepad.supports_rumble;
        else if (enable_touch)
            supports_rumble = FeedbackdRumble.get_instance ().available;
        else
            supports_rumble = false;

        layers = {};

        layers += new LayerData (0, null, null);

        layers[0].active = true;

        control_handlers = new HashTable<Control, ControlHandler> (direct_hash, direct_equal);
        key_handlers = new HashTable<Keyboard.Key, ControlHandler> (direct_hash, direct_equal);
        pointer_handlers = new HashTable<int, ControlHandler> (direct_hash, direct_equal);
        touch_handlers = new HashTable<string, ControlHandler> (str_hash, str_equal);

        var controller = controller_set.get_controller (controller_type);

        if (controller != null) {
            var keyboard_bindings = controller.get_keyboard_bindings ();
            if (keyboard_bindings != null) {
                try {
                    load_keyboard_bindings (controller, keyboard_bindings);
                } catch (BindingError e) {
                    warning ("Failed to load keyboard bindings: %s", e.message);
                }
            }

            if (gamepad != null) {
                var gamepad_bindings = controller.get_gamepad_bindings (gamepad);
                if (gamepad_bindings != null) {
                    try {
                        load_gamepad_bindings (controller, gamepad_bindings, layers[0]);
                    } catch (BindingError e) {
                        warning ("Failed to load gamepad bindings: %s", e.message);
                    }
                }
            }

            try {
                load_pointer_controls (controller);
            } catch (BindingError e) {
                warning ("Failed to load pointer controls: %s", e.message);
            }
        }

        var global_controller = controller_set.global_controller;

        if (global_controller != null) {
            var keyboard_bindings = global_controller.get_keyboard_bindings ();
            if (keyboard_bindings != null) {
                try {
                    load_keyboard_bindings (global_controller, keyboard_bindings);
                } catch (BindingError e) {
                    warning ("Failed to load keyboard bindings: %s", e.message);
                }
            }

            if (gamepad != null) {
                var gamepad_bindings = global_controller.get_gamepad_bindings (gamepad);
                if (gamepad_bindings != null) {
                    try {
                        load_gamepad_bindings (global_controller, gamepad_bindings, layers[0]);
                    } catch (BindingError e) {
                        warning ("Failed to load gamepad bindings: %s", e.message);
                    }
                }
            }

            try {
                load_pointer_controls (global_controller);
            } catch (BindingError e) {
                warning ("Failed to load pointer controls: %s", e.message);
            }
        }

        if (controller != null) {
            var overlay_name = controller.touch_overlay_name;
            if (overlay_name != null) {
                try {
                    load_touch_controls (controller, global_controller, overlay_name);
                } catch (BindingError e) {
                    warning ("Failed to load touch overlay: %s", e.message);
                }
            }
        }

        set_layer_active (layers[0], true);
        uses_pointer = (pointer_handlers.size () > 0);
    }

    private inline bool get_control_enabled (Control control) {
        return input_handler.get_control_enabled (player, control.id);
    }

    private ControlHandler ensure_handler (Control control) {
        if (!(control in control_handlers)) {
            var handler = ControlHandler.create (runner, player, control);

            control_handlers[control] = handler;
        }

        return control_handlers[control];
    }

    private void load_keyboard_bindings (
        PlatformController controller,
        KeyboardBindings bindings
    ) throws BindingError {
        if (!enable_keyboard)
            return;

        foreach (var key in bindings.list_key_bindings ()) {
            var parts = key.control.split (":", 2);

            if (key.key in key_handlers) {
                var control1 = key_handlers[key.key].get_id ();
                var control2 = parts[0];
                throw new BindingError.DUPLICATE_BINDING (
                    "Key %s cannot be bound to both '%s' and '%s'",
                    key.key.get_name (), control1, control2
                );
            }

            var control = controller.get_control (parts[0]);
            var qualifier = parts.length > 1 ? parts[1] : null;

            if (!get_control_enabled (control))
                continue;

            if (control == null) {
                throw new BindingError.INVALID_CONTROL (
                    "No such control: '%s'", key.control
                );
            }

            var handler = ensure_handler (control);
            if (!handler.add_key (key.key, qualifier)) {
                if (qualifier == null) {
                    throw new BindingError.INVALID_QUALIFIER (
                        "'%s' needs a qualifier", handler.get_id ()
                    );
                } else {
                    throw new BindingError.INVALID_QUALIFIER (
                        "Qualifier '%s' is not valid for '%s'",
                        qualifier, handler.get_id ()
                    );
                }
            }

            key_handlers[key.key] = handler;
        }
    }

    private void load_gamepad_bindings (
        PlatformController controller,
        GamepadBindings bindings,
        LayerData layer
    ) throws BindingError {
        if (gamepad == null)
            return;

        foreach (var binding in bindings.list_bindings ()) {
            if (binding.type == DPAD) {
                foreach (var dir in InputDirection.all ()) {
                    var dir_str = dir.to_string ();
                    var button = dir.get_button ();
                    var control = @"$(binding.control):$dir_str";

                    load_button_binding (controller, layer, button, control);
                }
            } else if (binding.type == BUTTON) {
                load_button_binding (controller, layer, binding.button, binding.control);
            } else if (binding.type == TRIGGER) {
                load_trigger_binding (controller, layer, binding.trigger, binding.control);
            } else if (binding.type == STICK) {
                if (binding.stick in layer.stick_data) {
                    var stick_id = binding.stick.get_id ();
                    var control1 = layer.stick_data[binding.stick].to_string ();
                    var control2 = binding.control;
                    throw new BindingError.DUPLICATE_BINDING (
                        "Stick '%s' cannot be bound to both '%s' and '%s'",
                        stick_id, control1, control2
                    );
                }

                var parts = binding.control.split ("|");

                if (parts.length != 1 && parts.length != InputDirection.N_DIRECTIONS) {
                    var stick_id = binding.stick.get_id ();
                    throw new BindingError.INVALID_BINDING (
                        "Stick %s can only be bound to a single stick, single d-pad or %d buttons",
                        stick_id, InputDirection.N_DIRECTIONS
                    );
                }

                if (parts.length == 1)
                    load_stick_to_single_control_binding (controller, layer, binding.stick, parts[0]);
                else
                    load_stick_to_buttons_binding (controller, layer, binding.stick, parts);
            } else {
                assert_not_reached ();
            }
        }

        foreach (var l in bindings.list_layers ()) {
            if (layer.index != 0) {
                throw new BindingError.INVALID_LAYER (
                    "Non-default layers cannot contain other layers"
                );
            }

            if (l.binding == null)
                continue;

            var binding = l.binding;

            var layer_data = new LayerData (
                layers.length, binding.button, binding.trigger
            );
            load_gamepad_bindings (controller, l.bindings, layer_data);
            layers += layer_data;
        }
    }

    private void load_button_binding (
        PlatformController controller,
        LayerData layer,
        Gamepad.Button button,
        string dest
    ) throws BindingError {
        var parts = dest.split (":", 2);

        var control = controller.get_control (parts[0]);
        var qualifier = parts.length > 1 ? parts[1] : null;

        if (!get_control_enabled (control))
            return;

        if (control == null) {
            throw new BindingError.INVALID_CONTROL (
                "No such control: '%s'", parts[0]
            );
        }

        var handler = ensure_handler (control);
        if (!handler.add_button (button, qualifier)) {
            if (qualifier == null) {
                throw new BindingError.INVALID_QUALIFIER (
                    "'%s' needs a qualifier", handler.get_id ()
                );
            } else {
                throw new BindingError.INVALID_QUALIFIER (
                    "Qualifier '%s' is not valid for '%s'",
                    qualifier, handler.get_id ()
                );
            }
        }

        if (button in layer.button_handlers) {
            var button_id = button.get_id ();
            var control1 = layer.button_handlers[button].get_id ();
            var control2 = handler.get_id ();
            throw new BindingError.DUPLICATE_BINDING (
                "Button '%s' cannot be bound to both '%s' and '%s'",
                button_id, control1, control2
            );
        } else {
            layer.button_handlers[button] = handler;
        }
    }

    private void load_trigger_binding (
        PlatformController controller,
        LayerData layer,
        Gamepad.Trigger trigger,
        string dest
    ) throws BindingError {
        var parts = dest.split (":", 2);

        var control = controller.get_control (parts[0]);
        var qualifier = parts.length > 1 ? parts[1] : null;

        if (!get_control_enabled (control))
            return;

        if (control == null) {
            throw new BindingError.INVALID_CONTROL (
                "No such control: '%s'", parts[0]
            );
        }

        var handler = ensure_handler (control);
        if (!handler.add_trigger (trigger, qualifier)) {
            if (qualifier == null) {
                throw new BindingError.INVALID_QUALIFIER (
                    "'%s' needs a qualifier", handler.get_id ()
                );
            } else {
                throw new BindingError.INVALID_QUALIFIER (
                    "Qualifier '%s' is not valid for '%s'",
                    qualifier, handler.get_id ()
                );
            }
        }

        if (trigger in layer.trigger_handlers) {
            var trigger_id = trigger.get_id ();
            var control1 = layer.trigger_handlers[trigger].get_id ();
            var control2 = handler.get_id ();
            throw new BindingError.DUPLICATE_BINDING (
                "Trigger '%s' cannot be bound to both '%s' and '%s'",
                trigger_id, control1, control2
            );
        } else {
            layer.trigger_handlers[trigger] = handler;
        }
    }

    private void load_stick_to_single_control_binding (
        PlatformController controller,
        LayerData layer,
        Gamepad.Stick stick,
        string dest
    ) throws BindingError {
        var parts = dest.split (":", 2);

        var control = controller.get_control (parts[0]);
        var qualifier = parts.length > 1 ? parts[1] : null;

        if (!get_control_enabled (control))
            return;

        if (control == null) {
            throw new BindingError.INVALID_CONTROL (
                "No such control: '%s'", parts[0]
            );
        }

        if (control.get_control_type () == BUTTON) {
            var stick_id = stick.get_id ();
            throw new BindingError.INVALID_BINDING (
                "Stick %s cannot be bound to a single button", stick_id
            );
        }

        var handler = ensure_handler (control);
        if (!handler.add_stick (stick, null, qualifier)) {
            if (qualifier == null) {
                throw new BindingError.INVALID_QUALIFIER (
                    "'%s' needs a qualifier", handler.get_id ()
                );
            } else {
                throw new BindingError.INVALID_QUALIFIER (
                    "Qualifier '%s' is not valid for '%s'",
                    qualifier, handler.get_id ()
                );
            }
        }

        StickData data = new StickData ();
        data.handler = handler;

        layer.stick_data[stick] = data;
    }

    private void load_stick_to_buttons_binding (
        PlatformController controller,
        LayerData layer,
        Gamepad.Stick stick,
        string[] dest
    ) throws BindingError {
        assert (dest.length == InputDirection.N_DIRECTIONS);

        StickData data = new StickData ();

        for (int i = 0; i < InputDirection.N_DIRECTIONS; i++) {
            if (dest[i] == "") {
                data.direction_handlers[i] = null;
                continue;
            }

            var parts = dest[i].split (":", 2);

            var control = controller.get_control (parts[0]);
            var qualifier = parts.length > 1 ? parts[1] : null;

            if (!get_control_enabled (control))
                continue;

            if (control == null) {
                throw new BindingError.INVALID_CONTROL (
                    "No such control: '%s'", parts[0]
                );
            }

            var handler = ensure_handler (control);
            if (!handler.add_stick (stick, i, qualifier)) {
                if (qualifier == null) {
                    throw new BindingError.INVALID_QUALIFIER (
                        "'%s' needs a qualifier", handler.get_id ()
                    );
                } else {
                    throw new BindingError.INVALID_QUALIFIER (
                        "Qualifier '%s' is not valid for '%s'",
                        qualifier, handler.get_id ()
                    );
                }
            }

            data.direction_handlers[i] = handler;
        }

        layer.stick_data[stick] = data;
    }

    private void load_touch_controls (
        PlatformController controller,
        PlatformController? global_controller,
        string touch_overlay_name
    ) throws BindingError {
        if (!enable_touch)
            return;

        var overlay = OverlayRegistry.get_instance ().get_overlay (touch_overlay_name);
        if (overlay == null)
            return;

        var layouts = overlay.get_layouts ();
        foreach (var layout_desc in layouts) {
            foreach (var plane_desc in layout_desc.planes) {
                foreach (var control_desc in plane_desc.controls) {
                    var parts = control_desc.id.split (":", 2);

                    if (parts[0] == "menu")
                        continue;

                    var control = controller.get_control (parts[0]);
                    if (control == null && global_controller != null)
                        control = global_controller.get_control (parts[0]);

                    if (!get_control_enabled (control))
                        continue;

                    var qualifier = parts.length > 1 ? parts[1] : null;

                    if (control == null) {
                        throw new BindingError.INVALID_CONTROL (
                            "No such control: '%s'", parts[0]
                        );
                    }

                    if (control_desc.element in touch_handlers)
                        continue;

                    var handler = ensure_handler (control);

                    var element = control_desc.element;
                    var type = control_desc.type;

                    if (!handler.add_touch (element, type, qualifier)) {
                        if (qualifier == null) {
                            throw new BindingError.INVALID_QUALIFIER (
                                "'%s' needs a qualifier", handler.get_id ()
                            );
                        } else {
                            throw new BindingError.INVALID_QUALIFIER (
                                "Qualifier '%s' is not valid for '%s'",
                                qualifier, handler.get_id ()
                            );
                        }
                    }

                    touch_handlers[element] = handler;
                }
            }
        }
    }

    private void load_pointer_controls (PlatformController controller) throws BindingError {
        var screens = controller.list_screens ();
        foreach (var screen in screens) {
            var control = controller.get_for_screen (screen);

            if (!get_control_enabled (control))
                continue;

            if (screen in pointer_handlers) {
                throw new BindingError.DUPLICATE_BINDING (
                    "Multiple pointer controls on the screen %d: %s and %s",
                    screen, pointer_handlers[screen].get_id (), control.id
                );
            }

            var handler = ensure_handler (control);
            handler.add_pointer (screen);

            pointer_handlers[screen] = handler;
        }
    }

    private LayerData? find_layer_for_button (Gamepad.Button button) {
        for (int i = 1; i < layers.length; i++) {
            if (layers[i].button == button)
                return layers[i];
        }

        return null;
    }

    private LayerData? find_layer_for_trigger (Gamepad.Trigger trigger) {
        for (int i = 1; i < layers.length; i++) {
            if (layers[i].trigger == trigger)
                return layers[i];
        }

        return null;
    }

    private LayerData? find_topmost_layer_for_button (Gamepad.Button button) {
        for (int i = layers.length - 1; i >= 0; i--) {
            var layer = layers[i];
            if (layer.buttons_held.contains (button))
                return layer;
        }

        for (int i = layers.length - 1; i >= 0; i--) {
            var layer = layers[i];

            if (!layer.active)
                continue;

            if (!(button in layer.button_handlers))
                continue;

            return layer;
        }

        return null;
    }

    private LayerData? find_topmost_layer_for_trigger (Gamepad.Trigger trigger) {
        for (int i = layers.length - 1; i >= 0; i--) {
            var layer = layers[i];
            if (layer.triggers_held.contains (trigger))
                return layer;
        }

        for (int i = layers.length - 1; i >= 0; i--) {
            var layer = layers[i];

            if (!layer.active)
                continue;

            if (!(trigger in layer.trigger_handlers))
                continue;

            return layer;
        }

        return null;
    }

    private LayerData? find_topmost_layer_for_stick (Gamepad.Stick stick) {
        for (int i = layers.length - 1; i >= 0; i--) {
            var layer = layers[i];

            if (!layer.active)
                continue;

            if (!(stick in layer.stick_data))
                continue;

            return layer;
        }

        return null;
    }

    public void button_pressed (Gamepad.Button button) {
        var layer_for_button = find_layer_for_button (button);
        if (layer_for_button != null) {
            set_layer_active (layer_for_button, true);
            return;
        }

        var layer = find_topmost_layer_for_button (button);
        if (layer == null)
            return;

        var handler = layer.button_handlers[button];
        if (handler == null)
            return;

        layer.buttons_held.add (button);

        handler.button_pressed (button);
    }

    public void button_released (Gamepad.Button button) {
        var layer_for_button = find_layer_for_button (button);
        if (layer_for_button != null) {
            set_layer_active (layer_for_button, false);
            return;
        }

        var layer = find_topmost_layer_for_button (button);
        if (layer == null)
            return;

        var handler = layer.button_handlers[button];
        if (handler == null)
            return;

        layer.buttons_held.remove (button);

        handler.button_released (button);
    }

    public void trigger_moved (Gamepad.Trigger trigger, double pressure) {
        var layer_for_trigger = find_layer_for_trigger (trigger);
        if (layer_for_trigger != null) {
            set_layer_active (layer_for_trigger, pressure > TRIGGER_THRESHOLD);
            return;
        }

        var layer = find_topmost_layer_for_trigger (trigger);
        if (layer == null)
            return;

        var handler = layer.trigger_handlers[trigger];
        if (handler == null)
            return;

        var held = layer.triggers_held.contains (trigger);
        if (!held && pressure > 0) {
            layer.triggers_held.add (trigger);
        } else if (held && pressure <= 0) {
            layer.triggers_held.remove (trigger);
        }

        handler.trigger_moved (trigger, pressure);
    }

    public void stick_moved (Gamepad.Stick stick, double x, double y) {
        var layer = find_topmost_layer_for_stick (stick);
        if (layer == null)
            return;

        stick_moved_for_handler (layer.stick_data[stick], stick, x, y);
    }

    private void stick_moved_for_handler (StickData data, Gamepad.Stick stick, double x, double y) {
        if (data.handler != null) {
            data.handler.stick_moved (stick, x, y);
            return;
        }

        for (int i = 0; i < InputDirection.N_DIRECTIONS; i++) {
            var handler = data.direction_handlers[i];

            if (handler != null)
                handler.stick_moved (stick, x, y);
        }
    }

    private void set_layer_active (LayerData layer, bool active) {
        if (!active)
            layer.active = false;

        foreach (var stick in layer.stick_data.get_keys ()) {
            double x = gamepad.get_stick_x (stick);
            double y = gamepad.get_stick_y (stick);

            var data = layer.stick_data[stick];

            var prev_layer = find_topmost_layer_for_stick (stick);
            if (prev_layer == null) {
                stick_moved_for_handler (
                    data, stick, active ? x : 0, active ? y : 0
                );

                continue;
            }

            if (prev_layer.index < layer.index) {
                var prev_data = prev_layer.stick_data[stick];

                if (active) {
                    stick_moved_for_handler (prev_data, stick, 0, 0);
                    stick_moved_for_handler (data, stick, x, y);
                } else {
                    stick_moved_for_handler (data, stick, 0, 0);
                    stick_moved_for_handler (prev_data, stick, x, y);
                }
            }
        }

        if (active)
            layer.active = true;
    }

    public bool key_pressed (Keyboard.Key key) {
        var handler = key_handlers[key];

        if (handler != null) {
            handler.key_pressed (key);
            return Gdk.EVENT_STOP;
        }

        return Gdk.EVENT_PROPAGATE;
    }

    public void key_released (Keyboard.Key key) {
        var handler = key_handlers[key];

        if (handler != null)
            handler.key_released (key);
    }

    public bool drag_begin (int screen_id, double x, double y) {
        var handler = pointer_handlers[screen_id];

        if (handler != null) {
            handler.drag_begin (x, y);
            active_screen = screen_id;
            return Gdk.EVENT_STOP;
        }

        return Gdk.EVENT_PROPAGATE;
    }

    public void drag_update (double x, double y) {
        if (active_screen < 0)
            return;

        var handler = pointer_handlers[active_screen];

        if (handler != null)
            handler.drag_update (x, y);
    }

    public void drag_end () {
        if (active_screen < 0)
            return;

        var handler = pointer_handlers[active_screen];

        if (handler != null)
            handler.drag_end ();

        active_screen = -1;
    }

    public void touch_button_pressed (string element) {
        var parts = element.split (":", 2);

        var handler = touch_handlers[element];
        if (handler == null)
            handler = touch_handlers[parts[0]];
        if (handler == null)
            return;

        var qualifier = parts.length > 1 ? parts[1] : null;

        handler.touch_button_pressed (parts[0], qualifier);
    }

    public void touch_button_released (string element) {
        var parts = element.split (":", 2);

        var handler = touch_handlers[element];
        if (handler == null)
            handler = touch_handlers[parts[0]];
        if (handler == null)
            return;

        var qualifier = parts.length > 1 ? parts[1] : null;

        handler.touch_button_released (parts[0], qualifier);
    }

    public void touch_stick_moved (string element, double x, double y) {
        var handler = touch_handlers[element];

        if (handler != null)
            handler.touch_stick_moved (element, x, y);
    }

    private void ensure_state (bool active) {
        if (enable_touch && !active) {
            foreach (var element in touch_handlers.get_keys ()) {
                var handler = touch_handlers[element];
                handler.touch_clear (element);
            }
        }

        if (enable_keyboard) {
            foreach (var key in key_handlers.get_keys ()) {
                var handler = key_handlers[key];

                if (!input_handler.get_key_pressed (key))
                    continue;

                if (active)
                    handler.key_pressed (key);
                else
                    handler.key_released (key);
            }
        }

        if (gamepad != null) {
            for (int i = 1; i < layers.length; i++) {
                var layer = layers[i];

                bool button_active, trigger_active;

                if (layer.button != null)
                    button_active = gamepad.get_button_pressed (layer.button);
                else
                    button_active = false;

                if (layer.trigger != null) {
                    double pressure = gamepad.get_trigger_pressure (layer.trigger);
                    trigger_active = pressure > TRIGGER_THRESHOLD;
                } else {
                    trigger_active = false;
                }

                set_layer_active (layer, active && (button_active || trigger_active));
            }

            foreach (var layer in layers) {
                foreach (var button in layer.button_handlers.get_keys ()) {
                    var handler = layer.button_handlers[button];

                    if (!gamepad.get_button_pressed (button))
                        continue;

                    if (handler != null) {
                        if (active)
                            handler.button_pressed (button);
                        else
                            handler.button_released (button);
                    }
                }

                foreach (var trigger in layer.trigger_handlers.get_keys ()) {
                    var handler = layer.trigger_handlers[trigger];

                    if (handler == null)
                        continue;

                    if (active) {
                        double pressure = gamepad.get_trigger_pressure (trigger);
                        handler.trigger_moved (trigger, pressure);
                    } else {
                        handler.trigger_moved (trigger, 0);
                    }
                }

                foreach (var stick in layer.stick_data.get_keys ()) {
                    var data = layer.stick_data[stick];

                    if (data.handler != null)
                        data.handler.stick_moved (stick, 0, 0);

                    if (data.direction_handlers != null) {
                        for (int i = 0; i < InputDirection.N_DIRECTIONS; i++) {
                            var handler = data.direction_handlers[i];

                            if (handler == null)
                                continue;

                            double x = active ? gamepad.get_stick_x (stick) : 0;
                            double y = active ? gamepad.get_stick_y (stick) : 0;

                            handler.stick_moved (stick, x, y);
                        }
                    }
                }
            }
        }
    }

    public void ensure_released () {
        ensure_state (false);
    }

    public void ensure_pressed () {
        ensure_state (true);
    }

    public string get_controller_type () {
        return controller_type;
    }

    public void rumble (double strong_magnitude, double weak_magnitude, uint16 milliseconds) {
        rumble_strong = strong_magnitude;
        rumble_weak = weak_magnitude;

        if (!supports_rumble)
            return;

        if (enable_touch) {
            var mobile_rumble = FeedbackdRumble.get_instance ();
            double magnitude = (strong_magnitude + weak_magnitude) / 2.0;

            mobile_rumble.rumble.begin (magnitude, milliseconds);
            return;
        }

        gamepad.rumble (strong_magnitude, weak_magnitude, milliseconds);
    }

    public bool handles_screen (int screen_id) {
        return uses_pointer && (screen_id in pointer_handlers);
    }
}
