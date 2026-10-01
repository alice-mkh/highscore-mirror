// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.InputDiagram : Gtk.Widget {
    private const double PRESSED_BUTTON_SCALE = 0.9;
    private const float TILT_PERSPECTIVE_MULTIPLIER = 2;
    private const float DPAD_TILT_ANGLE = 15;
    private const float DPAD_CENTER_AREA = 0.15f;
    private const float STICK_TILT_ANGLE = 10;
    private const float TRIGGER_TILT_ANGLE = 10;
    private const int ANIMATION_DURATION_MS = 100;

    public signal void element_clicked (string id, double x, double y);

    private Rsvg.Handle? handle;
    private Rsvg.Rectangle viewport;
    public double scale { get; private set; }

    public enum ElementType {
        DECORATION,
        DPAD,
        BUTTON,
        TRIGGER,
        STICK,
    }

    private abstract class ElementInfo {
        public string id;
        public string name;
        public ElementType type;
        public bool hidden;
        public bool dimmed;
        public ControlColor color = DEFAULT;

        public virtual void reset () {}

        public abstract Gsk.Transform? get_transform (InputDiagram diagram);
    }

    private class DecorationInfo : ElementInfo {
        public DecorationInfo (string id) {
            this.id = id;
            name = "";
            type = DECORATION;
        }

        public override Gsk.Transform? get_transform (InputDiagram diagram) {
            return null;
        }
    }

    private class DpadInfo : ElementInfo {
        public Adw.TimedAnimation animations[InputDirection.N_DIRECTIONS];
        public DpadBehavior behavior;

        public DpadInfo (string id, string name, InputDiagram diagram, DpadBehavior behavior) {
            this.id = id;
            this.name = name;
            this.behavior = behavior;
            type = DPAD;

            for (int i = 0; i < animations.length; i++) {
                var target = new Adw.CallbackAnimationTarget (diagram.queue_draw);

                animations[i] = new Adw.TimedAnimation (diagram, 0, 0, ANIMATION_DURATION_MS, target) {
                    easing = EASE_OUT,
                };
            }
        }

        public override void reset () {
            foreach (var animation in animations) {
                animation.pause ();
                animation.value_from = 0;
                animation.value_to = 0;
                animation.reset ();
            }
        }

        public override Gsk.Transform? get_transform (InputDiagram diagram) {
            double up_value = animations[InputDirection.UP].value;
            double down_value = animations[InputDirection.DOWN].value;
            double left_value = animations[InputDirection.LEFT].value;
            double right_value = animations[InputDirection.RIGHT].value;

            var transform = new Gsk.Transform ();

            float x_tilt = (float) (right_value - left_value);
            float y_tilt = (float) (down_value - up_value);

            var rect = diagram.get_element_bounds (id);

            if (behavior == THUMBSTICK) {
                var base_rect = diagram.get_element_bounds (@"$id-base");

                float distance = float.max (x_tilt.abs (), y_tilt.abs ());
                float angle = Math.atan2f (y_tilt, x_tilt);

                float x = Math.cosf (angle) * distance;
                float y = Math.sinf (angle) * distance;

                x *= (float) (base_rect.width - rect.width) / 2.0f;
                y *= (float) (base_rect.height - rect.height) / 2.0f;

                transform = transform.translate ({ x, y });
            } else {
                float angle = Math.atan2f (y_tilt, x_tilt);
                float size = (float) (rect.width + rect.height) / 2.0f;
                float origin_x, origin_y;

                if (behavior == LOOSE) {
                    origin_x = origin_y = 0;
                } else {
                    origin_x = Math.cosf (angle) * size / 2.0f * DPAD_CENTER_AREA;
                    origin_y = Math.sinf (angle) * size / 2.0f * DPAD_CENTER_AREA;
                }

                transform = transform.translate ({ -origin_x, -origin_y });

                transform = transform.perspective (size * TILT_PERSPECTIVE_MULTIPLIER);
                transform = transform.rotate_3d (
                    x_tilt * DPAD_TILT_ANGLE, Graphene.Vec3.y_axis ()
                );
                transform = transform.rotate_3d (
                    -y_tilt * DPAD_TILT_ANGLE, Graphene.Vec3.x_axis ()
                );

                transform = transform.translate ({ origin_x, origin_y });

                if (behavior == LOOSE) {
                    var base_rect = diagram.get_element_bounds (@"$id-base");

                    float size_x = (float) (base_rect.width - rect.width) / 2.0f;
                    float size_y = (float) (base_rect.height - rect.height) / 2.0f;

                    float distance = float.max (x_tilt.abs (), y_tilt.abs ());
                    float offset_x = Math.cosf (angle) * distance * size_x;
                    float offset_y = Math.sinf (angle) * distance * size_y;

                    transform = transform.translate ({ offset_x, offset_y });
                }
            }

            return transform;
        }
    }

    private class ButtonInfo : ElementInfo {
        public Adw.TimedAnimation animation;

        public ButtonInfo (string id, string name, InputDiagram diagram) {
            this.id = id;
            this.name = name;
            type = BUTTON;

            var target = new Adw.CallbackAnimationTarget (diagram.queue_draw);

            animation = new Adw.TimedAnimation (diagram, 0, 0, ANIMATION_DURATION_MS, target) {
                easing = EASE_OUT,
            };
        }

        public override void reset () {
            animation.pause ();
            animation.value_from = 0;
            animation.value_to = 0;
            animation.reset ();
        }

        public override Gsk.Transform? get_transform (InputDiagram diagram) {
            float scale = (float) Adw.lerp (
                1, PRESSED_BUTTON_SCALE, animation.value
            );

            var transform = new Gsk.Transform ();
            transform = transform.scale (scale, scale);

            return transform;
        }
    }

    private class TriggerInfo : ElementInfo {
        public double pressure;

        public TriggerInfo (string id, string name) {
            this.id = id;
            this.name = name;
            type = TRIGGER;
        }

        public override void reset () {
            pressure = 0;
        }

        public override Gsk.Transform? get_transform (InputDiagram diagram) {
            var transform = new Gsk.Transform ();

            var ink_rect = diagram.get_element_bounds (id);
            float size = (float) (ink_rect.width + ink_rect.height) / 2.0f;

            transform = transform.translate ({ 0, (float) ink_rect.height });
            transform = transform.perspective (size * TILT_PERSPECTIVE_MULTIPLIER);
            transform = transform.rotate_3d (
                (float) pressure * TRIGGER_TILT_ANGLE,
                Graphene.Vec3.x_axis ()
            );
            transform = transform.translate ({ 0, (float) ink_rect.height * -1 });

            return transform;
        }
    }

    private class StickInfo : ElementInfo {
        public double x;
        public double y;
        public Adw.TimedAnimation animation;

        public StickInfo (string id, string name, InputDiagram diagram) {
            this.id = id;
            this.name = name;
            type = STICK;

            var target = new Adw.CallbackAnimationTarget (diagram.queue_draw);

            animation = new Adw.TimedAnimation (diagram, 0, 0, ANIMATION_DURATION_MS, target) {
                easing = EASE_OUT,
            };
        }

        public override void reset () {
            x = y = 0;

            animation.pause ();
            animation.value_to = 0;
            animation.reset ();
        }

        public override Gsk.Transform? get_transform (InputDiagram diagram) {
            var base_rect = diagram.get_element_bounds (@"$id-base");
            var rect = diagram.get_element_bounds (id);

            float x = (float) (this.x * (base_rect.width - rect.width) / 2);
            float y = (float) (this.y * (base_rect.height - rect.height) / 2);
            float size = (float) (rect.width + rect.height) / 2.0f;

            float scale = (float) Adw.lerp (
                1, PRESSED_BUTTON_SCALE, animation.value
            );

            var transform = new Gsk.Transform ();

            transform = transform.perspective (size * TILT_PERSPECTIVE_MULTIPLIER);
            transform = transform.rotate_3d (
                (float) this.x * STICK_TILT_ANGLE, Graphene.Vec3.y_axis ()
            );
            transform = transform.rotate_3d (
                (float) (-this.y) * STICK_TILT_ANGLE, Graphene.Vec3.x_axis ()
            );

            transform = transform.translate ({ x, y });
            transform = transform.scale (scale, scale);

            return transform;
        }
    }

    private HashTable<string, ElementInfo> id_to_element;
    private ElementInfo[] elements;
    private ElementInfo? hovered_element;

    public bool height_for_width { get; set; }
    public double minimum_scale { get; set; default = -1; }
    public double natural_scale { get; set; default = -1; }
    public int natural_size { get; set; default = -1; }
    public bool interactive { get; set; }

    public string? active_element { get; set; }

    public bool always_dark { get; set; }

    public File? file { get; set; }

    construct {
        notify["file"].connect (reload_image);

        id_to_element = new HashTable<string, ElementInfo> (str_hash, str_equal);
        elements = {};

        var controller = new Gtk.EventControllerMotion ();
        controller.enter.connect (motion_cb);
        controller.motion.connect (motion_cb);
        controller.leave.connect (motion_leave_cb);
        add_controller (controller);

        var gesture = new Gtk.GestureClick ();
        gesture.released.connect (click_released_cb);
        add_controller (gesture);

        notify["height-for-width"].connect (queue_resize);
        notify["minimum-scale"].connect (queue_resize);
        notify["natural-scale"].connect (queue_resize);
        notify["natural-size"].connect (queue_resize);
        notify["interactive"].connect (queue_draw);
        notify["active-element"].connect (queue_draw);
        notify["always-dark"].connect (queue_draw);

        bind_property ("interactive", this, "has-tooltip", SYNC_CREATE);

        reload_image ();
    }

    static construct {
        set_css_name ("input-diagram");
    }

    protected override Gtk.SizeRequestMode get_request_mode () {
        if (height_for_width)
            return HEIGHT_FOR_WIDTH;

        return WIDTH_FOR_HEIGHT;
    }

    protected override void measure (
        Gtk.Orientation orientation,
        int for_size,
        out int minimum,
        out int natural,
        out int minimum_baseline,
        out int natural_baseline
    ) {
        if (unlikely (handle == null)) {
            minimum = natural = 0;
            minimum_baseline = natural_baseline = -1;
            return;
        }

        double image_width, image_height;

        handle.get_intrinsic_size_in_pixels (out image_width, out image_height);

        Gtk.Orientation main_orientation;

        if (height_for_width)
            main_orientation = VERTICAL;
        else
            main_orientation = HORIZONTAL;

        Rsvg.Rectangle bounds = { 0, 0, image_width, image_height };

        if (orientation == main_orientation && for_size >= 0) {
            double scale;

            if (height_for_width)
                scale = (double) for_size / bounds.width;
            else
                scale = (double) for_size / bounds.height;

            if (natural_scale > 0)
                scale = double.min (scale, natural_scale);

            if (minimum_scale > 0)
                scale = double.max (scale, minimum_scale);

            bounds.height *= scale;
            bounds.width *= scale;
        } else if (natural_scale > 0) {
            bounds.width *= natural_scale;
            bounds.height *= natural_scale;
        }

        minimum = 0;

        if (orientation != main_orientation && natural_size >= 0)
            natural = natural_size;
        else if (orientation == HORIZONTAL)
            natural = (int) Math.ceil (bounds.width);
        else
            natural = (int) Math.ceil (bounds.height);

        if (minimum_scale > 0 && for_size > 0 && orientation == main_orientation)
            minimum = natural;

        minimum_baseline = natural_baseline = -1;
    }

    protected override void size_allocate (int width, int height, int baseline) {
        if (unlikely (handle == null))
            return;

        double image_width, image_height;

        handle.get_intrinsic_size_in_pixels (out image_width, out image_height);

        viewport = { 0, 0, image_width, image_height };

        scale = double.min (
            (double) height / viewport.height,
            (double) width / viewport.width
        );

        if (natural_scale > 0)
            scale = double.min (scale, double.max (minimum_scale, natural_scale));

        viewport.width *= scale;
        viewport.height *= scale;

        viewport.x = (width - viewport.width) / 2;
        viewport.y = (height - viewport.height) / 2;
    }

    private void reload_image () {
        if (unlikely (file == null)) {
            handle = null;
            queue_resize ();
            return;
        }

        try {
            handle = new Rsvg.Handle.from_gfile_sync (file, FLAGS_NONE);
        } catch (Error e) {
            warning ("Failed to set up input diagram: %s", e.message);
            handle = null;
        }

        queue_resize ();
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (unlikely (handle == null))
            return;

        var fg_color = get_color ();

        foreach (var info in elements) {
            if (info.hidden)
                continue;

            if (!handle.has_sub (@"#$(info.id)"))
                continue;

            Gdk.RGBA rgba;

            bool is_active = info.id == active_element;

            if (info.color != DEFAULT) {
                var manager = Adw.StyleManager.get_default ();

                rgba = info.color.to_rgba (always_dark || manager.dark);
            } else {
                rgba = fg_color;
            }

            if (is_active)
                rgba.alpha *= info.dimmed ? 0.5f : 0.7f;
            else if (interactive && info == hovered_element)
                rgba.alpha *= info.dimmed ? 0.65f : 0.85f;
            else if (info.dimmed)
                rgba.alpha *= 0.4f;

            draw_element (snapshot, info.id, rgba, info.get_transform (this));
        }
    }

    private Rsvg.Rectangle? get_element_bounds (string element) {
        Rsvg.Rectangle? ink_rect = null;
        var id = @"#$element";

        try {
            handle.get_geometry_for_layer (id, viewport, out ink_rect, null);
        } catch (Error e) {
            return null;
        }

        ink_rect.x = (ink_rect.x - viewport.x) * scale + viewport.x;
        ink_rect.y = (ink_rect.y - viewport.y) * scale + viewport.y;
        ink_rect.width *= scale;
        ink_rect.height *= scale;

        return ink_rect;
    }

    private bool is_within (Rsvg.Rectangle bounds, double x, double y) {
        if (x < bounds.x)
            return false;
        if (y < bounds.y)
            return false;
        if (x > bounds.x + bounds.width)
            return false;
        if (y > bounds.y + bounds.height)
            return false;

        return true;
    }

    private void draw_element (
        Gtk.Snapshot snapshot,
        string element,
        Gdk.RGBA color,
        Gsk.Transform? transform
    ) {
        var ink_rect = get_element_bounds (element);
        var id = @"#$element";

        if (ink_rect == null)
            return;

        snapshot.save ();

        snapshot.translate ({ (float) ink_rect.x, (float) ink_rect.y });

        if (transform != null) {
            snapshot.translate ({ (float) ink_rect.width / 2, (float) ink_rect.height / 2 });
            snapshot.transform (transform);
            snapshot.translate ({ (float) ink_rect.width / -2, (float) ink_rect.height / -2 });
        }

        snapshot.push_mask (ALPHA);

        var snapshot2 = new Gtk.Snapshot ();

        Graphene.Rect rect = {
            { -1, -1 }, { (float) ink_rect.width + 2, (float) ink_rect.height + 2 }
        };
        var cr = snapshot2.append_cairo (rect);

        try {
            handle.render_element (cr, id, { 0, 0, ink_rect.width, ink_rect.height });
        } catch (Error e) {
            // ignore it since we're in the middle of making a mask node
        }

        snapshot.append_node (snapshot2.free_to_node ());

        snapshot.pop ();

        snapshot.append_color (color, rect);
        snapshot.pop ();

        snapshot.restore ();
    }

    private bool has_base (ElementInfo info) {
        if (info.type == STICK)
            return true;

        if (info.type == DPAD) {
            var dpad = info as DpadInfo;

            if (dpad.behavior == THUMBSTICK)
                return true;
        }

        return false;
    }

    private ElementInfo? find_element (double x, double y, out Rsvg.Rectangle? bounds = null) {
        foreach (var info in elements) {
            if (info.hidden || info.type == DECORATION)
                continue;

            var effective_info = info;

            if (has_base (info))
                effective_info = id_to_element[@"$(info.id)-base"];

            var rect = get_element_bounds (effective_info.id);
            if (rect == null)
                continue;

            if (is_within (rect, x, y)) {
                bounds = rect;
                return info;
            }
        }

        bounds = null;
        return null;
    }

    private void click_released_cb (int n_press, double x, double y) {
        if (!interactive)
            return;

        var info = find_element (x, y);

        if (info != null) {
            var bounds = get_element_bounds (info.id);

            double relative_x = ((x - bounds.x) / bounds.width).clamp (0, 1);
            double relative_y = ((y - bounds.y) / bounds.height).clamp (0, 1);

            element_clicked (info.id, relative_x, relative_y);
        }
    }

    private void motion_cb (double x, double y) {
        if (!interactive)
            return;

        var info = find_element (x, y);

        if (info != hovered_element) {
            hovered_element = info;
            queue_draw ();
        }
    }

    private void motion_leave_cb () {
        if (!interactive)
            return;

        if (hovered_element != null) {
            hovered_element = null;
            queue_draw ();
        }
    }

    private inline void add_element (ElementInfo info) {
        id_to_element[info.id] = info;
        elements += info;

        queue_resize ();
    }

    private inline void set_animation (Adw.TimedAnimation animation, bool pressed) {
        bool was_pressed = (animation.value_to > 0.5);
        if (was_pressed == pressed)
            return;

        animation.pause ();

        animation.value_from = animation.value;
        animation.value_to = pressed ? 1 : 0;

        animation.play ();
    }

    public void add_decoration (string id) {
        add_element (new DecorationInfo (id));
    }

    public void add_dpad (string id, string name, DpadBehavior behavior) {
        add_element (new DpadInfo (id, name, this, behavior));
    }

    public void add_button (string id, string name) {
        add_element (new ButtonInfo (id, name, this));
    }

    public void add_trigger (string id, string name) {
        add_element (new TriggerInfo (id, name));
    }

    public void add_stick (string id, string name) {
        add_element (new StickInfo (id, name, this));
    }

    public bool has_element (string id) {
        return id in id_to_element;
    }

    public bool has_visible_element (string id) {
        return has_element (id) && handle.has_sub (@"#$id");
    }

    public Graphene.Rect? get_bounds (string id) {
        var bounds = get_element_bounds (id);
        if (bounds == null)
            return null;

        return {
            { (float) bounds.x, (float) bounds.y },
            { (float) bounds.width, (float) bounds.height }
        };
    }

    public void clear () {
        id_to_element = new HashTable<string, ElementInfo> (str_hash, str_equal);
        elements = {};
        hovered_element = null;
        active_element = null;

        queue_resize ();
    }

    public void set_element_hidden (string id, bool hidden) requires (has_element (id)) {
        var info = id_to_element[id];

        info.hidden = hidden;

        queue_draw ();
    }

    public void set_element_dimmed (string id, bool dimmed) requires (has_element (id)) {
        var info = id_to_element[id];

        info.dimmed = dimmed;

        queue_draw ();
    }

    public void set_dpad_pressed (string id, InputDirection dir, bool pressed) requires (has_element (id)) {
        var info = id_to_element[id];

        assert (info.type == DPAD);

        var dpad = info as DpadInfo;

        set_animation (dpad.animations[dir], pressed);
    }

    public void set_button_pressed (string id, bool pressed) requires (has_element (id)) {
        var info = id_to_element[id];

        assert (info.type == BUTTON);

        var button = info as ButtonInfo;

        set_animation (button.animation, pressed);
    }

    public void set_trigger_pressure (string id, double pressure) requires (has_element (id)) {
        var info = id_to_element[id];

        assert (info.type == TRIGGER);

        var trigger = info as TriggerInfo;

        trigger.pressure = pressure;

        queue_draw ();
    }

    public void set_stick_position (string id, double x, double y) requires (has_element (id)) {
        var info = id_to_element[id];

        assert (info.type == STICK);

        var stick = info as StickInfo;

        stick.x = x;
        stick.y = y;

        queue_draw ();
    }

    public void set_stick_pressed (string id, bool pressed) requires (has_element (id)) {
        var info = id_to_element[id];

        assert (info.type == STICK);

        var stick = info as StickInfo;

        set_animation (stick.animation, pressed);
    }

    public void set_color (string id, ControlColor color) {
        var info = id_to_element[id];

        info.color = color;

        queue_draw ();
    }

    public void reset_input () {
        foreach (var info in elements)
            info.reset ();

        queue_draw ();
    }

    protected override bool query_tooltip (int x, int y, bool keyboard_tooltip, Gtk.Tooltip tooltip) {
        var element = find_element (x, y);
        if (element == null)
            return false;

        tooltip.set_custom (new IconLabel (element.name));

        return true;
    }
}
