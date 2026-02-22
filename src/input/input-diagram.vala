// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.InputDiagram : Gtk.Widget {
    private const double PRESSED_BUTTON_SCALE = 0.9;
    private const float DPAD_TILT_PERSPECTIVE = 75;
    private const float DPAD_TILT_ANGLE = 10;
    private const float TRIGGER_TILT_ANGLE = 7.5f;

    public signal void element_clicked (string id, int x, int y);

    private Rsvg.Handle? handle;
    private Rsvg.Rectangle viewport;
    private double global_scale;

    public enum ElementType {
        DECORATION,
        DPAD,
        BUTTON,
        TRIGGER,
        STICK,
    }

    private abstract class ElementInfo {
        public string id;
        public ElementType type;
        public bool hidden;
        public bool dimmed;

        public virtual void reset () {}

        public abstract Gsk.Transform? get_transform (InputDiagram diagram);
    }

    private class DecorationInfo : ElementInfo {
        public DecorationInfo (string id) {
            this.id = id;
            type = DECORATION;
        }

        public override Gsk.Transform? get_transform (InputDiagram diagram) {
            return null;
        }
    }

    private class DpadInfo : ElementInfo {
        public Adw.TimedAnimation animations[InputDirection.N_DIRECTIONS];
        public bool is_thumbstick;

        public DpadInfo (string id, InputDiagram diagram, bool is_thumbstick) {
            this.id = id;
            this.is_thumbstick = is_thumbstick;
            type = DPAD;

            for (int i = 0; i < animations.length; i++) {
                var target = new Adw.CallbackAnimationTarget (diagram.queue_draw);

                animations[i] = new Adw.TimedAnimation (diagram, 0, 0, 100, target) {
                    easing = EASE_OUT,
                };
            }
        }

        public override void reset () {
            foreach (var animation in animations) {
                animation.pause ();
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

            if (is_thumbstick) {
                var base_id = @"$id-base";

                float distance = float.max (x_tilt.abs (), y_tilt.abs ());
                float angle = Math.atan2f (y_tilt, x_tilt);

                float x = Math.cosf (angle) * distance;
                float y = Math.sinf (angle) * distance;

                try {
                    Rsvg.Rectangle base_rect, rect;
                    diagram.handle.get_geometry_for_layer (
                        @"#$base_id", diagram.viewport, out base_rect, null
                    );
                    diagram.handle.get_geometry_for_layer (
                        @"#$id", diagram.viewport, out rect, null
                    );

                    x *= (float) ((base_rect.width - rect.width) / 2 * diagram.global_scale);
                    y *= (float) ((base_rect.height - rect.height) / 2 * diagram.global_scale);
                } catch (Error e) {
                    return null;
                }

                transform = transform.translate ({ x, y });
            } else {
                transform = transform.perspective (DPAD_TILT_PERSPECTIVE);
                transform = transform.rotate_3d (
                    x_tilt * DPAD_TILT_ANGLE, Graphene.Vec3.y_axis ()
                );
                transform = transform.rotate_3d (
                    -y_tilt * DPAD_TILT_ANGLE, Graphene.Vec3.x_axis ()
                );
            }

            return transform;
        }
    }

    private class ButtonInfo : ElementInfo {
        public Adw.TimedAnimation animation;

        public ButtonInfo (string id, InputDiagram diagram) {
            this.id = id;
            type = BUTTON;

            var target = new Adw.CallbackAnimationTarget (diagram.queue_draw);

            animation = new Adw.TimedAnimation (diagram, 0, 0, 100, target) {
                easing = EASE_OUT,
            };
        }

        public override void reset () {
            animation.pause ();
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

        public TriggerInfo (string id) {
            this.id = id;
            type = TRIGGER;
        }

        public override void reset () {
            pressure = 0;
        }

        public override Gsk.Transform? get_transform (InputDiagram diagram) {
            var transform = new Gsk.Transform ();

            var ink_rect = diagram.get_element_bounds (id);
            transform = transform.translate ({ 0, (float) ink_rect.height });
            transform = transform.perspective (75);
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

        public StickInfo (string id, InputDiagram diagram) {
            this.id = id;
            type = STICK;

            var target = new Adw.CallbackAnimationTarget (diagram.queue_draw);

            animation = new Adw.TimedAnimation (diagram, 0, 0, 100, target) {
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
            float x = (float) this.x;
            float y = (float) this.y;

            try {
                var base_id = @"$id-base";

                Rsvg.Rectangle base_rect, rect;
                diagram.handle.get_geometry_for_layer (
                    @"#$base_id", diagram.viewport, out base_rect, null
                );
                diagram.handle.get_geometry_for_layer (
                    @"#$id", diagram.viewport, out rect, null
                );

                x *= (float) ((base_rect.width - rect.width) / 2 * diagram.global_scale);
                y *= (float) ((base_rect.height - rect.height) / 2 * diagram.global_scale);
            } catch (Error e) {
                return null;
            }

            float scale = (float) Adw.lerp (
                1, PRESSED_BUTTON_SCALE, animation.value
            );

            var transform = new Gsk.Transform ();
            transform = transform.translate ({ x, y });
            transform = transform.scale (scale, scale);

            return transform;
        }
    }

    private HashTable<string, ElementInfo> id_to_element;
    private ElementInfo[] elements;
    private ElementInfo? hovered_element;

    public bool height_for_width { get; set; }
    public bool can_shrink { get; set; }
    public int natural_size { get; set; default = -1; }
    public bool show_hover { get; set; }

    public string? active_element { get; set; }

    public string? uri { get; set; }

    construct {
        notify["uri"].connect (reload_image);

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

        notify["show-hidden"].connect (queue_resize);
        notify["height-for-width"].connect (queue_resize);
        notify["natural-size"].connect (queue_resize);
        notify["can-shrink"].connect (queue_resize);
        notify["show-hover"].connect (queue_draw);
        notify["active-element"].connect (queue_draw);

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

    private inline void union (ref Rsvg.Rectangle? rect1, Rsvg.Rectangle? rect2) {
        if (rect2 == null)
            return;

        if (rect1 == null) {
            rect1 = rect2;
            return;
        }

        double right1 = rect1.x + rect1.width;
        double right2 = rect2.x + rect2.width;
        double bottom1 = rect1.y + rect1.height;
        double bottom2 = rect2.y + rect2.height;

        rect1.x = double.min (rect1.x, rect2.x);
        rect1.y = double.min (rect1.y, rect2.y);
        rect1.width = double.max (right1, right2) - rect1.x;
        rect1.height = double.max (bottom1, bottom2) - rect1.y;
    }

    private Rsvg.Rectangle? get_element_logical_bounds (string element, Rsvg.Rectangle viewport) {
        Rsvg.Rectangle? rect = null;
        var id = @"#$element";

        try {
            handle.get_geometry_for_layer (id, viewport, out rect, null);
        } catch (Error e) {
            return null;
        }

        return rect;
    }

    private Rsvg.Rectangle? get_real_bounds (Rsvg.Rectangle viewport) {
        Rsvg.Rectangle? ret = null;

        foreach (var info in elements) {
            if (info.hidden)
                continue;

            union (ref ret, get_element_logical_bounds (info.id, viewport));
        }

        if (ret != null) {
            ret.x = viewport.x;
            ret.width = viewport.width;
        }

        return ret;
    }

    protected override void measure (
        Gtk.Orientation orientation,
        int for_size,
        out int minimum,
        out int natural,
        out int minimum_baseline,
        out int natural_baseline
    ) {
        if (handle == null) {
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

        Rsvg.Rectangle viewport = { 0, 0, image_width, image_height };

        var bounds = get_real_bounds (viewport);
        if (bounds == null) {
            minimum = natural = 0;
            minimum_baseline = natural_baseline = -1;
            return;
        }

        if (orientation == main_orientation && for_size >= 0) {
            if (height_for_width) {
                bounds.height *= (double) for_size / bounds.width;
                bounds.width = for_size;
            } else {
                bounds.width *= (double) for_size / bounds.height;
                bounds.height = for_size;
            }
        }

        minimum = 0;

        if (orientation != main_orientation && natural_size >= 0)
            natural = natural_size;
        else if (orientation == HORIZONTAL)
            natural = (int) Math.ceil (bounds.width);
        else
            natural = (int) Math.ceil (bounds.height);

        if (!can_shrink && for_size > 0 && orientation == main_orientation)
            minimum = natural;

        minimum_baseline = natural_baseline = -1;
    }

    protected override void size_allocate (int width, int height, int baseline) {
        if (handle == null)
            return;

        double image_width, image_height;

        handle.get_intrinsic_size_in_pixels (out image_width, out image_height);

        var bounds = get_real_bounds ({ 0, 0, image_width, image_height });
        if (bounds == null)
            return;

        viewport = bounds;

        global_scale = double.min (
            (double) height / viewport.height,
            (double) width / viewport.width
        );

        viewport.width *= global_scale;
        viewport.height *= global_scale;

        double scale = get_native ().get_surface ().scale;

        viewport.x = Math.round ((width - viewport.width) / 2 * scale) / scale;
        viewport.y = Math.round ((height - viewport.height) / 2 * scale) / scale;
    }

    protected override void realize () {
        base.realize ();

        get_native ().get_surface ().notify["scale"].connect (queue_draw);
    }

    protected override void unrealize () {
        get_native ().get_surface ().notify["scale"].disconnect (queue_draw);

        base.unrealize ();
    }

    private void reload_image () {
        if (uri == null)
            return;

        var file = File.new_for_uri (uri);

        try {
            var bytes = file.load_bytes (null, null);
            var data = bytes.get_data ();

            handle = new Rsvg.Handle.from_data (data);
        } catch (Error e) {
            warning ("Failed to set up input diagram: %s", e.message);
        }

        queue_resize ();
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (handle == null)
            return;

        var fg_color = get_color ();

        foreach (var info in elements) {
            if (info.hidden)
                continue;

            Gdk.RGBA rgba;

            bool is_active = info.id == active_element;

            if ((show_hover && info == hovered_element) || is_active) {
                var manager = Adw.StyleManager.get_default ();
                var accent = manager.accent_color;

                rgba = accent.to_standalone_rgba (manager.dark);

                if (is_active)
                    rgba.alpha *= 0.9f;
            } else {
                rgba = fg_color;
            }

            if (info.dimmed)
                rgba.alpha *= 0.3f;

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

        double scale = get_native ().get_surface ().scale;

        ink_rect.x = Math.floor (((ink_rect.x - viewport.x) * global_scale + viewport.x) * scale) / scale;
        ink_rect.y = Math.floor (((ink_rect.y - viewport.y) * global_scale + viewport.y) * scale) / scale;
        ink_rect.width = Math.ceil (ink_rect.width * global_scale * scale) / scale;
        ink_rect.height = Math.ceil (ink_rect.height * global_scale * scale) / scale;

        return ink_rect;
    }

    private bool is_within (string element, double x, double y) {
        var bounds = get_element_bounds (element);

        if (bounds == null)
            return false;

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

    private bool get_center (string element, out int x, out int y) {
        var bounds = get_element_bounds (element);

        if (bounds == null) {
            x = y = -1;
            return false;
        }

        x = (int) Math.round (bounds.x + bounds.width / 2.0);
        y = (int) Math.round (bounds.y + bounds.height);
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
            { 0, 0 }, { (float) ink_rect.width, (float) ink_rect.height }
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

    private void click_released_cb (int n_press, double x, double y) {
        int center_x, center_y;

        foreach (var info in elements) {
            if (info.hidden || info.type == DECORATION)
                continue;

            var effective_info = info;

            if (info.type == STICK)
                effective_info = id_to_element[@"$(info.id)-base"];

            if (is_within (effective_info.id, x, y)) {
                get_center (effective_info.id, out center_x, out center_y);

                element_clicked (info.id, center_x, center_y);
                return;
            }
        }
    }

    private void motion_cb (double x, double y) {
        foreach (var info in elements) {
            if (info.hidden || info.type == DECORATION)
                continue;

            var effective_info = info;

            if (info.type == STICK)
                effective_info = id_to_element[@"$(info.id)-base"];

            if (is_within (effective_info.id, x, y)) {
                if (hovered_element != info) {
                    hovered_element = info;
                    queue_draw ();
                }
                return;
            }
        }

        if (hovered_element != null) {
            hovered_element = null;
            queue_draw ();
        }
    }

    private void motion_leave_cb () {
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

    public void add_dpad (string id, bool is_thumbstick) {
        add_element (new DpadInfo (id, this, is_thumbstick));
    }

    public void add_button (string id) {
        add_element (new ButtonInfo (id, this));
    }

    public void add_trigger (string id) {
        add_element (new TriggerInfo (id));
    }

    public void add_stick (string id) {
        add_element (new StickInfo (id, this));
    }

    public void clear () {
        id_to_element = new HashTable<string, ElementInfo> (str_hash, str_equal);
        elements = {};
        hovered_element = null;
        active_element = null;

        queue_resize ();
    }

    public void set_element_hidden (string id, bool hidden) requires (id in id_to_element) {
        var info = id_to_element[id];

        info.hidden = hidden;

        queue_draw ();
    }

    public void set_element_dimmed (string id, bool dimmed) requires (id in id_to_element) {
        var info = id_to_element[id];

        info.dimmed = dimmed;

        queue_draw ();
    }

    public void set_dpad_pressed (string id, InputDirection dir, bool pressed) requires (id in id_to_element) {
        var info = id_to_element[id];

        assert (info.type == DPAD);

        var dpad = info as DpadInfo;

        set_animation (dpad.animations[dir], pressed);
    }

    public void set_button_pressed (string id, bool pressed) requires (id in id_to_element) {
        var info = id_to_element[id];

        assert (info.type == BUTTON);

        var button = info as ButtonInfo;

        set_animation (button.animation, pressed);
    }

    public void set_trigger_pressure (string id, double pressure) requires (id in id_to_element) {
        var info = id_to_element[id];

        assert (info.type == TRIGGER);

        var trigger = info as TriggerInfo;

        trigger.pressure = pressure;

        queue_draw ();
    }

    public void set_stick_position (string id, double x, double y) requires (id in id_to_element) {
        var info = id_to_element[id];

        assert (info.type == STICK);

        var stick = info as StickInfo;

        stick.x = x;
        stick.y = y;

        queue_draw ();
    }

    public void set_stick_pressed (string id, bool pressed) requires (id in id_to_element) {
        var info = id_to_element[id];

        assert (info.type == STICK);

        var stick = info as StickInfo;

        set_animation (stick.animation, pressed);
    }

    public void reset_input () {
        foreach (var info in elements)
            info.reset ();

        queue_draw ();
    }
}
