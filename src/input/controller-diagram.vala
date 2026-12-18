// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ControllerDiagram : Adw.Bin {
    private const int ANIMATION_DURATION_MS = 300;
    private const double BUTTON_PRESS_FRACTION = 0.3;

    public signal void control_clicked (Control control, Graphene.Rect bounds, double x, double y);

    public bool height_for_width { get; set; }
    public double minimum_scale { get; set; default = -1; }
    public double natural_scale { get; set; default = -1; }
    public int natural_size { get; set; default = -1; }
    public bool always_dark { get; set; }
    public bool interactive { get; set; }

    public Controller? controller { get; set; }

    private InputDiagram diagram;
    private Adw.TimedAnimation highlight_animation;

    private Control? highlighted_control;
    private string? highlighted_qualifier;

    private ulong discrete_animation_done_id;

    private HashTable<string, GenericSet<string?>> label_data;

    construct {
        diagram = new InputDiagram ();
        child = diagram;
        label_data = new HashTable<string, GenericSet<string>> (str_hash, str_equal);

        bind_property ("height-for-width", diagram, "height-for-width", SYNC_CREATE);
        bind_property ("minimum-scale", diagram, "minimum-scale", SYNC_CREATE);
        bind_property ("natural-scale", diagram, "natural-scale", SYNC_CREATE);
        bind_property ("natural-size", diagram, "natural-size", SYNC_CREATE);
        bind_property ("always-dark", diagram, "always-dark", SYNC_CREATE);
        bind_property ("interactive", diagram, "interactive", SYNC_CREATE);

        diagram.element_clicked.connect (element_clicked_cb);

        notify["controller"].connect (reload);

        reload ();

        var target = new Adw.CallbackAnimationTarget (animation_cb);
        highlight_animation = new Adw.TimedAnimation (
            this, 0, 1, ANIMATION_DURATION_MS, target
        ) {
            easing = EASE_IN_OUT,
            repeat_count = 0,
            alternate = true,
            // We use this animation as a timer more than anything
            follow_enable_animations_setting = false,
        };
    }

    private void reload () {
        if (controller == null)
            return;

        diagram.clear ();
        label_data.remove_all ();

        diagram.file = File.new_build_filename (
            Config.DATA_DIR, "controllers", @"$(controller.diagram_name).svg", null
        );

        add_controls ();
    }

    private void add_controls () {
        diagram.add_decoration ("background");

        foreach (var section in controller.list_sections ()) {
            foreach (var control in section.list_controls ()) {
                switch (control.get_control_type ()) {
                    case BUTTON:
                        var button = control as ButtonControl;
                        if (button.associated_stick != null)
                            break;

                        diagram.add_button (control.id, control.name);
                        break;
                    case DPAD:
                        var dpad = control as DpadControl;

                        diagram.add_decoration (@"$(control.id)-base");
                        diagram.add_decoration (@"$(control.id)-decoration");
                        diagram.add_dpad (control.id, control.name, dpad.behavior);
                        break;
                    case STICK:
                        diagram.add_decoration (@"$(control.id)-base");
                        diagram.add_decoration (@"$(control.id)-decoration");
                        diagram.add_stick (control.id, control.name);
                        break;
                    case TRIGGER:
                        diagram.add_trigger (control.id, control.name);
                        break;
                    case POINTER:
                        // Ignore
                        break;
                    case ROTARY:
                        // TODO actually have a control type for these
                        diagram.add_decoration (control.id);
                        break;
                    default:
                        assert_not_reached ();
                }

                var label_id = control.label_id;

                if (!(label_id in label_data)) {
                    label_data[label_id] = new GenericSet<string?> (str_hash, str_equal);

                    diagram.add_decoration (@"$label_id-label");
                }

                label_data[label_id].add (control.id);

                var color = control.color;

                if (color != DEFAULT)
                    diagram.set_color (control.id, color);
            }
        }

        update_dimmed ();
    }

    private void element_clicked_cb (string id, double x, double y) {
        var bounds = diagram.get_bounds (id);

        foreach (var section in controller.list_sections ()) {
            foreach (var control in section.list_controls ()) {
                if (id == control.id) {
                    control_clicked (control, bounds, x, y);
                    return;
                }
            }
        }
    }

    private void animation_cb (double value) {
        if (highlighted_control == null)
            return;

        bool pressed = value > (1.0 - BUTTON_PRESS_FRACTION);

        switch (highlighted_control.get_control_type ()) {
            case BUTTON:
                var button = highlighted_control as ButtonControl;
                if (button.associated_stick != null)
                    diagram.set_stick_pressed (button.associated_stick.id, pressed);
                else
                    diagram.set_button_pressed (highlighted_control.id, pressed);
                break;
            case DPAD:
                var dir = InputDirection.from_string (highlighted_qualifier);
                diagram.set_dpad_pressed (highlighted_control.id, dir, pressed);
                break;
            case STICK:
                var dir = InputDirection.from_string (highlighted_qualifier);
                diagram.set_stick_position (
                    highlighted_control.id,
                    value * dir.get_x (),
                    value * dir.get_y ()
                );
                break;
            case TRIGGER:
                diagram.set_trigger_pressure (highlighted_control.id, value);
                break;
            case ROTARY:
                // TODO
                break;
            case POINTER:
                // Ignore
                break;
        }
    }

    protected override void map () {
        base.map ();

        if (highlighted_control != null) {
            if (discrete_animation_done_id > 0) {
                highlight_animation.disconnect (discrete_animation_done_id);
                discrete_animation_done_id = 0;
            }

            highlight_animation.value_from = 0;
            highlight_animation.reverse = false;
            highlight_animation.repeat_count = 0;
            highlight_animation.duration = ANIMATION_DURATION_MS;
            highlight_animation.play ();
        }
    }

    private void update_dimmed () {
        foreach (var section in controller.list_sections ()) {
            foreach (var control in section.list_controls ()) {
                bool dim = highlighted_control != null && highlighted_control != control;

                if (highlighted_control != null && highlighted_control.get_control_type () == BUTTON) {
                    var button = highlighted_control as ButtonControl;
                    if (button.associated_stick == control)
                        dim = false;
                }

                switch (control.get_control_type ()) {
                    case BUTTON:
                        var button = control as ButtonControl;
                        if (button.associated_stick != null)
                            break;

                        diagram.set_element_dimmed (control.id, dim);
                        break;
                    case TRIGGER:
                        diagram.set_element_dimmed (control.id, dim);
                        break;
                    case DPAD:
                    case STICK:
                        diagram.set_element_dimmed (control.id, dim);
                        diagram.set_element_dimmed (@"$(control.id)-base", dim);
                        diagram.set_element_dimmed (@"$(control.id)-decoration", dim);
                        break;
                    case POINTER:
                        // Ignore
                        break;
                    case ROTARY:
                        // TODO actually have a control type for these
                        diagram.set_element_dimmed (control.id, dim);
                        break;
                    default:
                        assert_not_reached ();
                }
            }
        }

        foreach (var id in label_data.get_keys ()) {
            bool dim = highlighted_control != null;

            if (dim) {
                var controls = label_data[id];

                foreach (var control_id in controls) {
                    var control = controller.get_control (control_id);

                    if (highlighted_control.get_control_type () == BUTTON) {
                        var button = highlighted_control as ButtonControl;
                        if (button.associated_stick == control) {
                            dim = false;
                            break;
                        }
                    }

                    if (highlighted_control == control) {
                        dim = false;
                        break;
                    }
                }
            }

            diagram.set_element_dimmed (@"$id-label", dim);
        }
    }

    public void highlight_control (Control? control, string? qualifier) {
        if (control == highlighted_control && qualifier == highlighted_qualifier)
            return;

        if (discrete_animation_done_id > 0) {
            highlight_animation.disconnect (discrete_animation_done_id);
            discrete_animation_done_id = 0;
        }

        if (highlighted_control != null) {
            highlight_animation.reset ();
            diagram.reset_input ();
        }

        if (control != null && diagram.has_visible_element (control.id)) {
            highlighted_control = control;
            highlighted_qualifier = qualifier;
        } else {
            highlighted_control = null;
            highlighted_qualifier = null;
        }

        update_dimmed ();

        if (highlighted_control != null) {
            var type = highlighted_control.get_control_type ();

            highlight_animation.reverse = false;

            // Start animation normally
            if (type != BUTTON && type != DPAD) {
                highlight_animation.value_from = 0;
                highlight_animation.repeat_count = 0;
                highlight_animation.duration = ANIMATION_DURATION_MS;
                highlight_animation.play ();
                return;
            }

            // Start animation in the middle from BUTTON_PRESS_FRACTION
            highlight_animation.value_from = BUTTON_PRESS_FRACTION;
            highlight_animation.duration = (int) Math.round (
                (1.0 - BUTTON_PRESS_FRACTION) * ANIMATION_DURATION_MS
            );
            highlight_animation.repeat_count = 1;

            // Then once it finishes, start the actual animation in reverse
            discrete_animation_done_id = highlight_animation.done.connect (
                discrete_animation_done_cb
            );

            highlight_animation.play ();
        }
    }

    private void discrete_animation_done_cb () {
        highlight_animation.disconnect (discrete_animation_done_id);
        discrete_animation_done_id = 0;

        highlight_animation.pause ();

        highlight_animation.value_from = 0;
        highlight_animation.reverse = true;
        highlight_animation.repeat_count = 0;
        highlight_animation.duration = ANIMATION_DURATION_MS;

        highlight_animation.play ();
    }
}
