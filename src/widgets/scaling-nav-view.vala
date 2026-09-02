// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ScalingNavView : Gtk.Widget {
    public signal Graphene.Rect? get_subpage_bounds ();

    private const float THUMBNAIL_RADIUS = 12;
    private const float WINDOW_RADIUS = 15;
    private const double SPRING_DAMPING = 0.75;
    private const double SPRING_STIFFNESS = 350;

    private Adw.NavigationPage? _main;
    public Adw.NavigationPage? main {
        get { return _main; }
        set {
            if (main == value)
                return;

            if (main != null)
                main.unparent ();

            _main = value;

            if (main != null) {
                main.set_parent (this);
                main.set_child_visible (!show_subpage);
            }
        }
    }

    private Adw.NavigationPage? _subpage;
    public Adw.NavigationPage? subpage {
        get { return _subpage; }
        set {
            if (subpage == value)
                return;

            if (subpage != null)
                subpage.unparent ();

            _subpage = value;

            if (subpage != null) {
                subpage.set_parent (this);
                subpage.set_child_visible (show_subpage);
            }
        }
    }

    public Gtk.Widget? thumbnail { get; set; }

    private bool _show_subpage;
    public bool show_subpage {
        get { return _show_subpage; }
        set {
            if (show_subpage == value)
                return;

            _show_subpage = value;

            action_set_enabled ("navigation.pop", show_subpage);

            if (main != null) {
                main.set_child_visible (true);

                if (show_subpage)
                    main.hiding ();
                else
                    main.showing ();
            }

            if (subpage != null) {
                subpage.set_child_visible (true);

                if (show_subpage)
                    subpage.showing ();
                else
                    subpage.hiding ();
            }

            queue_resize ();

            if (thumbnail != null)
                thumbnail.opacity = 0;

            transition.pause ();
            transition.value_from = transition.value;
            transition.value_to = show_subpage ? 1 : 0;
            transition.play ();
        }
    }

    private Adw.SpringAnimation transition;

    construct {
        action_set_enabled ("navigation.pop", show_subpage);

        transition = new Adw.SpringAnimation (
            this, 0, 1, new Adw.SpringParams (1, 1, SPRING_STIFFNESS),
            new Adw.CallbackAnimationTarget (transition_cb)
        );

        transition.epsilon = 0.0025;

        transition.done.connect (transition_done_cb);

        var settings = get_settings ();

        settings.notify["gtk-interface-reduced-motion"].connect (update_reduced_motion_cb);

        update_reduced_motion_cb ();

        inset_mode = EXTEND;
    }

    static construct {
        install_action ("navigation.pop", null, widget => {
            var self = widget as ScalingNavView;

            self.show_subpage = false;
        });
    }

    ~ScalingNavView () {
        var settings = get_settings ();

        settings.notify["gtk-interface-reduced-motion"].disconnect (update_reduced_motion_cb);
    }

    private void update_reduced_motion_cb () {
        bool reduce = WidgetUtils.get_reduce_motion (this);

        transition.spring_params = new Adw.SpringParams (
            reduce ? 1 : SPRING_DAMPING, 1, SPRING_STIFFNESS
        );
    }

    protected override void measure (
        Gtk.Orientation orientation,
        int for_size,
        out int minimum,
        out int natural,
        out int minimum_baseline,
        out int natural_baseline
    ) {
        minimum = natural = 0;

        if (main != null && main.get_child_visible () && main.should_layout ()) {
            int child_min, child_nat;

            main.measure (
                orientation, for_size,
                out child_min, out child_nat, null, null
            );

            minimum = int.max (minimum, child_min);
            natural = int.max (natural, child_nat);
        }

        if (subpage != null && subpage.get_child_visible () && subpage.should_layout ()) {
            int child_min, child_nat;

            subpage.measure (
                orientation, for_size,
                out child_min, out child_nat, null, null
            );

            minimum = int.max (minimum, child_min);
            natural = int.max (natural, child_nat);
        }

        minimum_baseline = natural_baseline = -1;
    }

    protected override void size_allocate (int width, int height, int baseline) {
        var inset = get_inset ();

        if (main != null && main.get_child_visible () && main.should_layout ()) {
            main.allocate_inset (inset);
            main.allocate (width, height, baseline, null);
        }

        if (subpage != null && subpage.get_child_visible () && subpage.should_layout ()) {
            subpage.allocate_inset (inset);
            subpage.allocate (width, height, baseline, null);
        }
    }

    protected override void dispose () {
        base.dispose ();

        if (main != null) {
            main.unparent ();
            main = null;
        }

        if (subpage != null) {
            subpage.unparent ();
            subpage = null;
        }
    }

    private void transition_cb (double value) {
        queue_draw ();
    }

    private void transition_done_cb () {
        if (thumbnail != null)
            thumbnail.opacity = 1;

        if (show_subpage) {
            if (main != null) {
                main.set_child_visible (false);
                main.hidden ();
            }

            if (subpage != null)
                subpage.shown ();
        } else {
            if (subpage != null) {
                subpage.set_child_visible (false);
                subpage.hidden ();
            }

            if (main != null)
                main.shown ();
        }

        queue_resize ();
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (transition.state != PLAYING) {
            base.snapshot (snapshot);
            return;
        }

        if (likely (main != null))
            snapshot_child (main, snapshot);

        if (unlikely (subpage == null))
            return;

        Graphene.Rect source = {};
        if (unlikely (thumbnail != null && !thumbnail.compute_bounds (this, out source)))
            return;

        if (WidgetUtils.get_reduce_motion (this) || thumbnail == null) {
            if (likely (thumbnail != null)) {
                Gsk.RoundedRect thumbnail_clip = {};
                thumbnail_clip.init_from_rect (source, THUMBNAIL_RADIUS);
                snapshot.push_rounded_clip (thumbnail_clip);

                snapshot.save ();
                snapshot.translate (source.origin);
                thumbnail.snapshot (snapshot);
                snapshot.restore ();
            }

            snapshot.pop ();
            snapshot.push_opacity (transition.value.clamp (0, 1));
            snapshot_child (subpage, snapshot);
            snapshot.pop ();

            return;
        }

        var inset = get_inset ();

        Graphene.Rect target = {
            { -inset.left, -inset.top },
            {
                get_width () + inset.left + inset.right,
                get_height () + inset.top + inset.bottom
            }
        };
        Graphene.Rect target_without_insets = {
            { 0, 0 }, { get_width (), get_height () }
        };
        var display_bounds = get_subpage_bounds () ?? target_without_insets;
        display_bounds.origin.x += inset.left;
        display_bounds.origin.y += inset.top;
        display_bounds.size.width -= inset.left + inset.right;
        display_bounds.size.height -= inset.top + inset.bottom;

        Graphene.Rect inset_source = { source.origin, display_bounds.size };

        float game_scale;

        if (inset_source.size.width > inset_source.size.height)
            game_scale = source.size.width / inset_source.size.width;
        else
            game_scale = source.size.height / inset_source.size.height;

        inset_source.size.width *= game_scale;
        inset_source.size.height *= game_scale;
        inset_source.origin.x -= (inset_source.size.width - source.size.width) / 2.0f;
        inset_source.origin.y -= (inset_source.size.height - source.size.height) / 2.0f;

        inset_source.origin.x -= display_bounds.origin.x * game_scale;
        inset_source.origin.y -= display_bounds.origin.y * game_scale;

        inset_source.size.width += (target.size.width - display_bounds.size.width) * game_scale;
        inset_source.size.height += (target.size.height - display_bounds.size.height) * game_scale;

        Graphene.Rect thumbnail_target = {};

        if (target.size.width > target.size.height) {
            thumbnail_target.origin.x = display_bounds.origin.x +
                (display_bounds.size.width - display_bounds.size.height) / 2.0f;
            thumbnail_target.origin.y = display_bounds.origin.y;
            thumbnail_target.size.width = display_bounds.size.height;
            thumbnail_target.size.height = display_bounds.size.height;
        } else {
            thumbnail_target.origin.x = display_bounds.origin.x;
            thumbnail_target.origin.y = display_bounds.origin.y +
                (display_bounds.size.height - display_bounds.size.width) / 2.0f;
            thumbnail_target.size.width = display_bounds.size.width;
            thumbnail_target.size.height = display_bounds.size.width;
        }

        var clip_bounds = source.interpolate (target, transition.value);
        var subpage_bounds = inset_source.interpolate (target_without_insets, transition.value);
        var thumbnail_bounds = source.interpolate (thumbnail_target, transition.value);

        var root = get_root ();
        bool is_round = root != null && WidgetUtils.is_window_round (root);

        float window_radius = is_round ? WINDOW_RADIUS : 0.0f;
        float radius = (float) Adw.lerp (
            THUMBNAIL_RADIUS, window_radius, transition.value.clamp (0, 1)
        );

        var manager = Adw.StyleManager.get_default ();
        float dim_opacity = manager.dark ? 0.5f : 0.14f;
        Gdk.RGBA rgba = { 0, 0, 0, (float) (dim_opacity * transition.value.clamp (0, 1)) };
        snapshot.append_color (rgba, target);

        if (likely (transition.value > 0)) {
            Gsk.RoundedRect clip = {};
            clip.init_from_rect (clip_bounds, radius);
            snapshot.push_rounded_clip (clip);

            snapshot.append_color ({ 0, 0, 0, 1 }, clip_bounds);
        }

        if (transition.value < 0.5) {
            Gsk.RoundedRect thumbnail_clip = {};
            thumbnail_clip.init_from_rect (thumbnail_bounds, THUMBNAIL_RADIUS);
            snapshot.push_rounded_clip (thumbnail_clip);

            snapshot.save ();
            snapshot.translate (thumbnail_bounds.origin);
            snapshot.scale (
                thumbnail_bounds.size.width / source.size.width,
                thumbnail_bounds.size.height / source.size.height
            );
            thumbnail.snapshot (snapshot);
            snapshot.restore ();

            snapshot.pop ();
        }

        float scale = float.max (
            subpage_bounds.size.width / target_without_insets.size.width,
            subpage_bounds.size.height / target_without_insets.size.height
        );

        snapshot.push_opacity ((transition.value * 2.0).clamp (0.0, 1.0));
        snapshot.translate (subpage_bounds.origin);
        snapshot.scale (scale, scale);
        snapshot_child (subpage, snapshot);
        snapshot.pop ();

        if (likely (transition.value > 0))
            snapshot.pop ();
    }
}
