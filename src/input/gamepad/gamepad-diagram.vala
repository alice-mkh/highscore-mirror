// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.GamepadDiagram : Adw.Bin {
    public signal void button_clicked (Gamepad.Button button, Graphene.Rect bounds);
    public signal void dpad_clicked (Graphene.Rect bounds);
    public signal void trigger_clicked (Gamepad.Trigger trigger, Graphene.Rect bounds);
    public signal void stick_clicked (Gamepad.Stick stick, Graphene.Rect bounds);

    public bool height_for_width { get; set; }
    public double minimum_scale { get; set; default = -1; }
    public double natural_scale { get; set; default = -1; }
    public int natural_size { get; set; default = -1; }
    public bool interactive { get; set; }

    public string? active_control { get; set; }

    private bool _show_input;
    public bool show_input {
        get { return _show_input; }
        set {
            if (gamepad != null && show_input)
                unregister_input ();

            _show_input = value;

            if (gamepad != null && show_input)
                register_input ();

            queue_draw ();
        }
    }

    private Gamepad? _gamepad;
    public Gamepad gamepad {
        get { return _gamepad; }
        set {
            if (gamepad != null && show_input)
                unregister_input ();

            _gamepad = value;

            if (gamepad != null && show_input)
                register_input ();
        }
    }

    public GamepadType gamepad_type { get; set; }

    private InputDiagram diagram;
    private string[] dimmed_controls;

    construct {
        diagram = new InputDiagram ();
        child = diagram;

        bind_property ("height-for-width", diagram, "height-for-width", SYNC_CREATE);
        bind_property ("minimum-scale", diagram, "minimum-scale", SYNC_CREATE);
        bind_property ("natural-scale", diagram, "natural-scale", SYNC_CREATE);
        bind_property ("natural-size", diagram, "natural-size", SYNC_CREATE);
        bind_property ("interactive", diagram, "interactive", SYNC_CREATE);
        bind_property ("active-control", diagram, "active-element", SYNC_CREATE);

        diagram.element_clicked.connect (element_clicked_cb);

        notify["gamepad"].connect (reload);
        notify["gamepad-type"].connect (reload);

        reload ();
    }

    ~GamepadDiagram () {
        if (gamepad != null && show_input)
            unregister_input ();
    }

    private void reload () {
        if (gamepad_type == null)
            return;

        diagram.clear ();
        diagram.file = File.new_build_filename (
            Config.DATA_DIR,
            "gamepads",
            @"$(gamepad_type.id).svg",
            null
        );

        add_controls ();
        update_active ();
    }

    private void add_controls () {
        diagram.add_decoration ("background");

        diagram.add_decoration ("dpad-base");
        diagram.add_decoration ("dpad-decoration");
        diagram.add_dpad (
            "dpad", gamepad_type.get_dpad_name (), gamepad_type.dpad_behavior
        );

        foreach (var button in Gamepad.Button.all ()) {
            // Skip dpad buttons
            if (button.get_direction () != null)
                continue;

            var id = gamepad_type.get_button_id (button);
            var name = gamepad_type.get_button_display_name (button);

            if (id == null || name == null)
                continue;

            diagram.add_button (id, name);
        }

        foreach (var trigger in Gamepad.Trigger.all ()) {
            var id = gamepad_type.get_trigger_id (trigger);
            var name = gamepad_type.get_trigger_display_name (trigger);

            if (id == null || name == null)
                continue;

            if (gamepad_type.has_digital_triggers)
                diagram.add_button (id, name);
            else
                diagram.add_trigger (id, name);
        }

        foreach (var stick in Gamepad.Stick.all ()) {
            var id = gamepad_type.get_stick_id (stick);
            var name = gamepad_type.get_stick_name (stick);

            if (id == null || name == null)
                continue;

            diagram.add_decoration (@"$id-base");
            diagram.add_decoration (@"$id-decoration");
            diagram.add_stick (id, name);
        }
    }

    private void set_active (string id, bool active) {
        if (!diagram.has_element (id))
            return;

        diagram.set_element_dimmed (id, !active || id in dimmed_controls);
    }

    private void update_active () {
        bool has_dpad = gamepad == null || gamepad.has_dpad ();

        set_active ("dpad", has_dpad);
        set_active ("dpad-base", has_dpad);
        set_active ("dpad-decoration", has_dpad);

        foreach (var button in Gamepad.Button.all ()) {
            // Skip dpad buttons
            if (button.get_direction () != null)
                continue;

            var id = gamepad_type.get_button_id (button);

            if (id == null)
                continue;

            set_active (id, gamepad == null || gamepad.has_button (button));
        }

        foreach (var trigger in Gamepad.Trigger.all ()) {
            var id = gamepad_type.get_trigger_id (trigger);
            if (id == null)
                continue;

            set_active (id, gamepad == null || gamepad.has_trigger (trigger));
        }

        foreach (var stick in Gamepad.Stick.all ()) {
            var id = gamepad_type.get_stick_id (stick);
            if (id == null)
                continue;

            bool has_stick = gamepad == null || gamepad.has_stick (stick);

            set_active (id, has_stick);
            set_active (@"$id-base", has_stick);
            set_active (@"$id-decoration", has_stick);
        }
    }

    private void button_changed (Gamepad.Button button) {
        assert (gamepad != null);

        bool pressed = gamepad.get_button_pressed (button);

        var dir = button.get_direction ();

        if (dir != null) {
            if (diagram.has_element ("dpad"))
                diagram.set_dpad_pressed ("dpad", dir, pressed);
            return;
        }

        foreach (var stick in Gamepad.Stick.all ()) {
            var btn = stick.get_button ();

            if (btn == button) {
                var id = gamepad_type.get_stick_id (stick);

                if (diagram.has_element (id))
                    diagram.set_stick_pressed (id, pressed);

                return;
            }
        }

        var id = gamepad_type.get_button_id (button);

        if (!diagram.has_element (id))
            return;

        diagram.set_button_pressed (id, pressed);
    }

    private void trigger_moved (Gamepad.Trigger trigger, double value) {
        var id = gamepad_type.get_trigger_id (trigger);

        if (!diagram.has_element (id))
            return;

        if (gamepad_type.has_digital_triggers)
            diagram.set_button_pressed (id, value > 0.5);
        else
            diagram.set_trigger_pressure (id, value);
    }

    private void stick_moved (Gamepad.Stick stick, double x, double y) {
        var id = gamepad_type.get_stick_id (stick);

        if (!diagram.has_element (id))
            return;

        diagram.set_stick_position (id, x, y);
    }

    private void register_input () {
        gamepad.button_pressed.connect (button_changed);
        gamepad.button_released.connect (button_changed);
        gamepad.trigger_moved.connect (trigger_moved);
        gamepad.stick_moved.connect (stick_moved);
        gamepad.missing_changed.connect (update_active);
    }

    private void unregister_input () {
        gamepad.button_pressed.disconnect (button_changed);
        gamepad.button_released.disconnect (button_changed);
        gamepad.trigger_moved.disconnect (trigger_moved);
        gamepad.stick_moved.disconnect (stick_moved);
        gamepad.missing_changed.disconnect (update_active);

        diagram.reset_input ();
    }

    private void element_clicked_cb (string id, double x, double y) {
        var bounds = diagram.get_bounds (id);

        if (id == "dpad") {
            dpad_clicked (bounds);
            return;
        }

        foreach (var button in Gamepad.Button.all ()) {
            if (button.get_direction () != null)
                continue;

            var button_id = gamepad_type.get_button_id (button);

            if (id == button_id) {
                button_clicked (button, bounds);
                return;
            }
        }

        foreach (var trigger in Gamepad.Trigger.all ()) {
            var trigger_id = gamepad_type.get_trigger_id (trigger);

            if (id == trigger_id) {
                trigger_clicked (trigger, bounds);
                return;
            }
        }

        foreach (var stick in Gamepad.Stick.all ()) {
            var stick_id = gamepad_type.get_stick_id (stick);

            if (id == stick_id) {
                stick_clicked (stick, bounds);
                return;
            }
        }
    }

    public void set_dimmed_controls (string[] controls) {
        dimmed_controls = controls;

        update_active ();
    }
}
