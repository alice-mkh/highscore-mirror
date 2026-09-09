// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.ControlsViewSection : Adw.Bin {
    public ControlSection section { get; construct; }
    public string[]? control_ids { get; construct; }
    public unowned KeyboardBindings? keyboard_bindings { get; construct; }
    public unowned GamepadBindings? gamepad_bindings { get; construct; }
    public unowned Gamepad? gamepad { get; construct; }
    public bool inverted { get; construct; }
    public ControlsView.Side side { get; construct; }

    private Gtk.Box box;

    private Gtk.SizeGroup inputs_group;

    private Control[] controls;
    private bool needs_title;

    public ControlsViewSection (
        ControlSection section,
        string[]? control_ids,
        KeyboardBindings? keyboard_bindings,
        GamepadBindings? gamepad_bindings,
        Gamepad? gamepad,
        bool inverted,
        ControlsView.Side side
    ) {
        Object (
            section: section,
            control_ids: control_ids,
            keyboard_bindings: keyboard_bindings,
            gamepad_bindings: gamepad_bindings,
            gamepad: gamepad,
            inverted: inverted,
            side: side
        );
    }

    construct {
        box = new Gtk.Box (VERTICAL, 0);
        child = box;

        if (control_ids != null) {
            controls = {};

            foreach (var id in control_ids)
                controls += section.get_control (id);
        } else {
            controls = section.list_controls ();
        }

        inputs_group = new Gtk.SizeGroup (HORIZONTAL);

        needs_title = true;

        foreach (var control in controls) {
            add_control (control, null);

            var qualifiers = control.get_qualifiers ();

            if (qualifiers.length > 0) {
                foreach (var qualifier in qualifiers)
                    add_control (control, qualifier);
            }
        }

        visible = box.get_first_child () != null;

        if (section.title != null && needs_title && false) { // TODO
            var title = new Gtk.Label (section.title) {
                xalign = 0,
            };

            title.add_css_class ("title-4");

            box.prepend (title);
        }

        add_css_class ("section");

        if (inverted)
            add_css_class ("inverted");
    }

    private void add_control (Control control, string? qualifier) {
        if (!control.enabled)
            return;

        var name = control.get_short_name_for_qualifier (qualifier);
        GamepadBinding[]? bindings = null;
        Keyboard.Key[]? keys = null;
        bool first = true;
        bool pointer = false;

        if (control.get_control_type () == POINTER) {
            pointer = true;
        } else if (gamepad_bindings != null) {
            bindings = gamepad_bindings.get_bindings_for_control (control.id, qualifier, true);
            if (bindings.length == 0)
                return;
        } else {
            keys = keyboard_bindings.get_keys_for_control (control.id, qualifier);
            if (keys.length == 0)
                return;
        }

        var row = new Gtk.Box (HORIZONTAL, 0) {
            hexpand = false,
        };

        row.add_css_class ("row");

        var name_bin = new Adw.Bin ();

        var label = new IconLabel (name) {
            halign = START,
            hexpand = true,
        };
        name_bin.child = label;

        row.append (name_bin);

        var inputs_bin = new Adw.Bin ();

        var inputs_box = new Gtk.Box (HORIZONTAL, 0) {
            halign = inverted ? Gtk.Align.END : Gtk.Align.START,
        };

        inputs_box.add_css_class ("inputs");

        inputs_bin.child = inputs_box;

        foreach (var binding in bindings) {
            string? icon_name = null;
            string? tooltip_text = null;

            switch (binding.type) {
                case DPAD:
                    if (!gamepad.has_dpad ())
                        continue;

                    tooltip_text = gamepad.gamepad_type.get_dpad_name ();
                    icon_name = gamepad.gamepad_type.get_dpad_icon_name ();
                    break;
                case BUTTON:
                    if (!gamepad.has_button (binding.button))
                        continue;

                    tooltip_text = gamepad.gamepad_type.get_button_display_name (binding.button);
                    icon_name = gamepad.gamepad_type.get_button_icon_name (binding.button);
                    break;
                case TRIGGER:
                    if (!gamepad.has_trigger (binding.trigger))
                        continue;

                    tooltip_text = gamepad.gamepad_type.get_trigger_display_name (binding.trigger);
                    icon_name = gamepad.gamepad_type.get_trigger_icon_name (binding.trigger);
                    break;
                case STICK:
                    if (!gamepad.has_stick (binding.stick))
                        continue;

                    tooltip_text = gamepad.gamepad_type.get_stick_name (binding.stick, binding.direction);
                    icon_name = gamepad.gamepad_type.get_stick_icon_name (binding.stick, binding.direction);
                    break;
                default:
                    assert_not_reached ();
            }

            if (icon_name == null)
                continue;

            if (!first) {
                var slash = new Gtk.Label ("/");

                slash.add_css_class ("dimmed");

                inputs_box.append (slash);
            }

            var icon = new Gtk.Image.from_icon_name (icon_name) {
                has_tooltip = true,
            };
            inputs_box.append (icon);

            icon.add_css_class ("gamepad-icon");
            icon.add_css_class (
                icon_name.replace ("gamepad-", "").replace ("-symbolic", "")
            );

            icon.query_tooltip.connect ((x, y, keyboard_mode, tooltip) => {
                tooltip.set_custom (new IconLabel (tooltip_text));

                return Gdk.EVENT_STOP;
            });

            first = false;
        }

        foreach (var key in keys) {
            if (!first) {
                var slash = new Gtk.Label ("/");

                slash.add_css_class ("dimmed");

                inputs_box.append (slash);
            }

            var keycap = new KeycapDisplay (key) {
                mask = true,
            };
            inputs_box.append (keycap);

            first = false;
        }

        if (pointer) {
            if (!first) {
                var slash = new Gtk.Label ("/");

                slash.add_css_class ("dimmed");

                inputs_box.append (slash);
            }

            var icon = new Gtk.Image.from_icon_name ("pointer-input-symbolic");
            icon.add_css_class ("pointer-icon");

            inputs_box.append (icon);

            first = false;
        }

        if (first)
            return;

        if (inverted)
            row.append (inputs_bin);
        else
            row.prepend (inputs_bin);

        inputs_group.add_widget (inputs_bin);

        box.append (row);

        if (needs_title && name == section.title)
            needs_title = false;
    }

    public Control[] get_controls () {
        return controls;
    }
}

[GtkTemplate (ui = "/app/drey/Highscore/display/overlay-menu/controls/controls-view.ui")]
public class Highscore.ControlsView : Adw.Bin {
    private const float CONTROLS_OUTSET = 6;
    private const float CONNECTION_LINE_WIDTH = 2;
    private const float CONNECTION_LINE_RADIUS = 3;
    private const float MINIMUM_HORIZONTAL_DISTANCE = 12;

    private const int N_LAYOUTS = 3;

    public enum LayoutMode {
        REGULAR,
        VERTICAL,
        NARROW,
        WIDE;
    }

    public enum Side {
        TOP,
        BOTTOM,
        LEFT,
        RIGHT;

        public Gtk.Orientation get_orientation () {
            switch (this) {
                case TOP:
                case BOTTOM:
                    return HORIZONTAL;
                case LEFT:
                case RIGHT:
                    return VERTICAL;
                default:
                    assert_not_reached ();
            }
        }

        public bool is_horizontal () {
            return this == TOP || this == BOTTOM;
        }

        public Gtk.Align get_halign () {
            switch (this) {
                case TOP:
                case BOTTOM:
                    return FILL;
                case LEFT:
                    return START;
                case RIGHT:
                    return END;
                default:
                    assert_not_reached ();
            }
        }

        public Gtk.Align get_valign () {
            switch (this) {
                case TOP:
                    return END;
                case BOTTOM:
                    return START;
                case LEFT:
                case RIGHT:
                    return FILL;
                default:
                    assert_not_reached ();
            }
        }
    }

    public LayoutMode mode { get; set; }

    private Controller? _controller;
    public Controller? controller {
        get { return _controller; }
        set {
            if (value == controller)
                return;

            if (controller != null)
                controller.bindings_changed.disconnect (reload);

            _controller = value;

            if (controller != null)
                controller.bindings_changed.connect (reload);

            reload ();
        }
    }

    public Gamepad? gamepad { get; set; }
    public Runner? runner { get; construct; }

    private KeyboardBindings? keyboard_bindings;
    private GamepadBindings? gamepad_bindings;

    private ControlsViewSection[] sections;

    [GtkChild]
    private unowned ControllerDiagram diagram;
    [GtkChild]
    private unowned Gtk.Box top_box;
    [GtkChild]
    private unowned Gtk.Box bottom_box;
    [GtkChild]
    private unowned Gtk.Box left_box;
    [GtkChild]
    private unowned Gtk.Box right_box;

    private Settings settings;

    public ControlsView (Runner? runner, Gamepad? gamepad) {
        Object (runner: runner, gamepad: gamepad);
    }

    construct {
        settings = new Settings ("app.drey.Highscore");
        sections = {};

        notify["controller"].connect (reload);
        notify["gamepad"].connect (reload);
        notify["mask-keys"].connect (recreate_sections);
        notify["mode"].connect (recreate_sections);

        if (runner != null)
            runner.controls_enabled_changed.connect (recreate_sections);

        reload ();
    }

    ~ControlsView () {
        if (runner != null)
            runner.controls_enabled_changed.disconnect (recreate_sections);

        if (controller != null)
            controller.bindings_changed.disconnect (reload);
    }

    static construct {
        set_css_name ("controls-view");
    }

    private void reload () {
        if (controller == null)
            return;

        if (gamepad != null) {
            keyboard_bindings = null;
            gamepad_bindings = controller.get_gamepad_bindings (gamepad);
        } else {
            keyboard_bindings = controller.get_keyboard_bindings ();
            gamepad_bindings = null;
        }

        recreate_sections ();
    }

    private void add_sections (ControllerLayout layout, Gtk.Box box, Side side) {
        foreach (var line in layout.get_lines ()) {
            var line_widget = new Gtk.Box (side.get_orientation (), 6);

            bool has_spacing = false;
            int n_sections = 0, i = 0;
            bool has_leading_space = false;
            bool has_trailing_space = false;

            var elements = line.get_elements ();

            foreach (var element in elements) {
                if (element is ControllerLayout.Section)
                    n_sections++;
            }

            if (elements.length > 0) {
                has_leading_space = (elements[0] is ControllerLayout.Spacing);
                has_trailing_space = (elements[elements.length - 1] is ControllerLayout.Spacing);
            }

            foreach (var element in elements) {
                if (element is ControllerLayout.Spacing) {
                    var spacing_element = element as ControllerLayout.Spacing;

                    for (uint j = 0; j < spacing_element.get_size (); j++) {
                        var spacer = new Adw.Bin ();

                        if (side.is_horizontal ())
                            spacer.hexpand = true;
                        else
                            spacer.vexpand = true;

                        line_widget.append (spacer);
                    }

                    has_spacing = true;
                } else if (element is ControllerLayout.Section) {
                    var section_element = element as ControllerLayout.Section;
                    var section = controller.get_section (section_element.get_id ());
                    bool inverted = false;

                    if (side == RIGHT)
                        inverted = true;
                    else if (side != LEFT) {
                        if (n_sections == 1)
                            inverted = has_leading_space && !has_trailing_space;
                        else
                            inverted = i >= (int) Math.ceil ((double) n_sections / 2.0);
                    }

                    var widget = new ControlsViewSection (
                        section, section_element.get_controls (),
                        keyboard_bindings, gamepad_bindings, gamepad,
                        inverted, side
                    ) {
                        halign = side.get_halign (),
                        valign = side.get_valign (),
                    };

                    sections += widget;

                    line_widget.append (widget);

                    i++;
                } else {
                    assert_not_reached ();
                }
            }

            if (side.is_horizontal ())
                line_widget.halign = has_spacing ? Gtk.Align.FILL : Gtk.Align.CENTER;
            else
                line_widget.valign = has_spacing ? Gtk.Align.FILL : Gtk.Align.CENTER;

            box.append (line_widget);
        }

        box.visible = true;
    }

    private void recreate_sections () {
        while (top_box.get_first_child () != null)
            top_box.remove (top_box.get_first_child ());

        while (bottom_box.get_first_child () != null)
            bottom_box.remove (bottom_box.get_first_child ());

        while (left_box.get_first_child () != null)
            left_box.remove (left_box.get_first_child ());

        while (right_box.get_first_child () != null)
            right_box.remove (right_box.get_first_child ());

        top_box.visible = false;
        bottom_box.visible = false;
        left_box.visible = false;
        right_box.visible = false;

        sections = {};

        if (controller == null)
            return;

        bool has_gamepad = gamepad != null && gamepad_bindings != null;

        if (keyboard_bindings == null && !has_gamepad)
            return;

        ControllerLayout? top_layout, bottom_layout, left_layout, right_layout;

        switch (mode) {
            case REGULAR:
                top_layout    = controller.top_layout;
                bottom_layout = controller.bottom_layout;
                left_layout   = controller.left_layout;
                right_layout  = controller.right_layout;
                break;
            case VERTICAL:
                top_layout    = controller.vertical_top_layout ??
                                controller.top_layout;
                bottom_layout = controller.vertical_bottom_layout ??
                                controller.bottom_layout;
                left_layout   = null;
                right_layout  = null;
                break;
            case NARROW:
                top_layout    = controller.narrow_top_layout ??
                                controller.vertical_top_layout ??
                                controller.top_layout;
                bottom_layout = controller.narrow_bottom_layout ??
                                controller.vertical_bottom_layout ??
                                controller.bottom_layout;
                left_layout   = null;
                right_layout  = null;
                break;
            case WIDE:
                top_layout    = null;
                bottom_layout = null;
                left_layout   = controller.wide_left_layout ??
                                controller.left_layout;
                right_layout  = controller.wide_right_layout ??
                                controller.right_layout;
                break;
            default:
                assert_not_reached ();
        }

        if (top_layout != null)
            add_sections (top_layout, top_box, TOP);
        else
            top_box.visible = false;

        if (bottom_layout != null)
            add_sections (bottom_layout, bottom_box, BOTTOM);
        else
            bottom_box.visible = false;

        if (left_layout != null)
            add_sections (left_layout, left_box, LEFT);
        else
            left_box.visible = false;

        if (right_layout != null)
            add_sections (right_layout, right_box, RIGHT);
        else
            right_box.visible = false;
    }

    // Treat rect as a rounded rectangle with the maximum possible radius - basically pill shaped
    // Find intersection from the center of this rectangle to the given point
    private Graphene.Point find_intersection (Graphene.Rect rect, Graphene.Point point) {
        var center_2d = rect.get_center ();
        Graphene.Point3D center = {};
        center.init (center_2d.x, center_2d.y, 0);

        Graphene.Vec3 direction = {};
        direction.init (point.x - center.x, point.y - center.y, 0);
        direction.normalize ();

        Graphene.Ray ray = {};
        ray.init (center, direction);

        float r, inset_x, inset_y;

        if (rect.size.width > rect.size.height) {
            r = rect.size.height / 2.0f;
            inset_x = r;
            inset_y = 0;
        } else {
            r = rect.size.width / 2.0f;
            inset_x = 0;
            inset_y = r;
        }

        Graphene.Point3D min = {}, max = {};
        min.init (rect.origin.x + inset_x, rect.origin.y + inset_y, 0);
        max.init (
            rect.origin.x + rect.size.width - inset_x,
            rect.origin.y + rect.size.height - inset_y,
            0
        );

        Graphene.Box box = {};
        box.init (min, max);

        float t;
        if (ray.intersect_box (box, out t) != LEAVE) {
            // We have a square, treat it like a circle instead
            r = float.max (rect.size.width, rect.size.height) / 2.0f;

            var intersection = ray.get_position_at (r);

            return { intersection.x, intersection.y };
        }

        Graphene.Point3D start_center = {}, end_center = {};
        start_center.init (rect.origin.x + r, rect.origin.y + r, 0);
        end_center.init (
            rect.origin.x + rect.size.width - r,
            rect.origin.y + rect.size.height - r,
            0
        );

        Graphene.Sphere start = {}, end = {};
        start.init (start_center, r);
        end.init (end_center, r);

        var intersection = ray.get_position_at (t);

        float t1 = -1, t2 = -1;

        ray.init (intersection, direction);

        if (start.contains_point (intersection))
            assert (ray.intersect_sphere (start, out t1) == LEAVE);
        if (end.contains_point (intersection))
            assert (ray.intersect_sphere (end, out t2) == LEAVE);

        if (t1 > 0 || t2 > 0)
            intersection = ray.get_position_at (float.max (t1, t2));

        return { intersection.x, intersection.y };
    }

    private Gsk.Path? get_connect_path (
        Graphene.Rect control_bounds,
        Graphene.Rect section_bounds,
        ControlsViewSection section
    ) {
        Graphene.Point attachment = {};
        float x1, x2, y, c;
        int corner;

        var start = control_bounds.get_center ();

        x1 = section_bounds.origin.x;
        x2 = x1 + section_bounds.size.width;
        c = (x1 + x2) / 2.0f;

        if (section.side == TOP)
            y = section_bounds.origin.y + section_bounds.size.height;
        else
            y = section_bounds.origin.y;

        if (section.side == LEFT) {
            attachment.x = start.x - (start.y - y).abs ();
            corner = 2;
        } else if (section.side == RIGHT) {
            attachment.x = start.x + (start.y - y).abs ();
            corner = 1;
        } else if (start.x < x1 - MINIMUM_HORIZONTAL_DISTANCE) {
            attachment.x = x1;
            corner = 1;
        } else if (MINIMUM_HORIZONTAL_DISTANCE + x2 < start.x) {
            attachment.x = x2;
            corner = 2;
        } else if ((start.x - c).abs () < 1) {
            attachment.x = start.x;
            corner = 0;
        } else if (section.inverted) {
            attachment.x = float.max (start.x, c);
            corner = 0;
        } else {
            attachment.x = float.min (start.x, c);
            corner = 0;
        }

        attachment.y = y;

        start = find_intersection (control_bounds, attachment);

        var builder = new Gsk.PathBuilder ();
        builder.move_to (start.x, start.y);

        if (corner == 0) {
            builder.line_to (attachment.x, attachment.y);
            builder.move_to (x1, y);
            builder.line_to (x2, y);

            return builder.to_path ();
        }

        Graphene.Point end_point = { (corner == 1) ? x2 : x1, y };
        Graphene.Point control_point = { attachment.x, attachment.y };

        if (corner == 1)
            attachment.x += CONNECTION_LINE_RADIUS;
        else
            attachment.x -= CONNECTION_LINE_RADIUS;

        Graphene.Vec2 dir = {};

        dir.init (start.x - control_point.x, start.y - control_point.y);
        dir = dir.normalize ().scale (CONNECTION_LINE_RADIUS);

        Graphene.Point before_point = {};
        before_point.init_from_vec2 (control_point.to_vec2 ().add (dir));

        builder.line_to (before_point.x, before_point.y);
        builder.quad_to (control_point.x, control_point.y, attachment.x, attachment.y);
        builder.line_to (end_point.x, end_point.y);

        return builder.to_path ();
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        base.snapshot (snapshot);

        if (controller == null || !diagram.should_layout ())
            return;

        var color = get_color ();
        var stroke = new Gsk.Stroke (CONNECTION_LINE_WIDTH);

        stroke.set_line_join (ROUND);
        stroke.set_line_cap (ROUND);

        foreach (var section_widget in sections) {
            Graphene.Rect control_bounds = {}, section_bounds = {};
            bool has_controls = false;

            if (!section_widget.visible)
                continue;

            foreach (var control in section_widget.get_controls ()) {
                var bounds = diagram.get_bounds (control.id);
                if (bounds == null)
                    continue;

                if (has_controls)
                    control_bounds = control_bounds.union (bounds);
                else
                    control_bounds = bounds;

                has_controls = true;
            }

            if (!has_controls)
                continue;

            // Translate diagram coordinates to ours
            Graphene.Point start = control_bounds.get_top_left ();
            Graphene.Point end = control_bounds.get_bottom_right ();

            assert (diagram.compute_point (this, start, out start));
            assert (diagram.compute_point (this, end, out end));

            control_bounds.origin = start;
            control_bounds.size = { end.x - start.x, end.y - start.y };

            float outset = CONTROLS_OUTSET * (float) diagram.scale;
            control_bounds = control_bounds.inset (-outset, -outset);

            assert (section_widget.compute_bounds (this, out section_bounds));

            if (section_bounds.size.width < 0.5 || section_bounds.size.height < 0.5)
                continue;

            var path = get_connect_path (
                control_bounds, section_bounds, section_widget
            );
            if (path == null)
                continue;

            snapshot.append_stroke (path, stroke, color);
        }
    }
}
