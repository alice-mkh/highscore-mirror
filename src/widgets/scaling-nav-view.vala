// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ScalingNavView : Gtk.Widget {
    public signal Gtk.Border get_subpage_insets ();

    private const float THUMBNAIL_RADIUS = 12;
    private const float WINDOW_RADIUS = 15;
    private const uint TRANSITION_DURATION = 400;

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

            transition.pause ();
            transition.value_from = transition.value;
            transition.value_to = show_subpage ? 1 : 0;
            transition.play ();
        }
    }

    private Adw.TimedAnimation transition;

    construct {
        action_set_enabled ("navigation.pop", show_subpage);

        transition = new Adw.TimedAnimation (
            this, 0, 1, TRANSITION_DURATION,
            new Adw.CallbackAnimationTarget (transition_cb)
        ) {
            easing = EASE,
        };

        transition.done.connect (transition_done_cb);
    }

    static construct {
        set_layout_manager_type (typeof (Gtk.BinLayout));

        install_action ("navigation.pop", null, widget => {
            var self = widget as ScalingNavView;

            self.show_subpage = false;
        });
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
    }

    private bool should_round_corners () {
        var root = get_root ();

        if (root == null || !(root is Gtk.Window) || !root.get_realized ())
            return false;

        var surface = root.get_surface () as Gdk.Toplevel;
        var state = surface.get_state ();

        if (FULLSCREEN in state || MAXIMIZED    in state || TILED in state ||
            TOP_TILED  in state || BOTTOM_TILED in state ||
            LEFT_TILED in state || RIGHT_TILED  in state) {
            return false;
        }

        if (!root.has_css_class ("csd") || root.has_css_class ("solid-csd"))
            return false;

        return true;
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (transition.state != PLAYING) {
            base.snapshot (snapshot);
            return;
        }

        if (main != null)
            snapshot_child (main, snapshot);

        if (subpage == null)
            return;

        Graphene.Rect source_bounds = {};
        assert (thumbnail.compute_bounds (this, out source_bounds));

        if (WidgetUtils.get_reduce_motion (this) || thumbnail == null) {
            Gsk.RoundedRect thumbnail_clip = {};
            thumbnail_clip.init_from_rect (source_bounds, THUMBNAIL_RADIUS);
            snapshot.push_rounded_clip (thumbnail_clip);

            snapshot.save ();
            snapshot.translate (source_bounds.origin);
            thumbnail.snapshot (snapshot);
            snapshot.restore ();

            snapshot.pop ();

            snapshot.push_opacity (transition.value);
            snapshot_child (subpage, snapshot);
            snapshot.pop ();

            return;
        }

        float w = get_width ();
        float h = get_height ();

        var insets = get_subpage_insets ();

        Graphene.Rect target_bounds = {{ 0, 0 }, { w, h }};

        Graphene.Rect game_target_bounds = {
            { insets.left, insets.top },
            { w - insets.left - insets.right, h - insets.top - insets.bottom }
        };

        Graphene.Rect game_source_bounds = {
            source_bounds.origin, game_target_bounds.size
        };

        float game_scale = source_bounds.size.height / game_source_bounds.size.height;

        game_source_bounds.size.width *= game_scale;
        game_source_bounds.size.height *= game_scale;
        game_source_bounds.origin.x -= (game_source_bounds.size.width - source_bounds.size.width) / 2.0f;
        game_source_bounds.origin.y -= (game_source_bounds.size.height - source_bounds.size.height) / 2.0f;

        game_source_bounds.origin.x -= insets.left * game_scale;
        game_source_bounds.origin.y -= insets.top * game_scale;

        game_source_bounds.size.width += (insets.left + insets.right) * game_scale;
        game_source_bounds.size.height += (insets.top + insets.bottom) * game_scale;

        Graphene.Rect thumbnail_target_bounds = {};

        if (game_target_bounds.size.width > game_target_bounds.size.height) {
            thumbnail_target_bounds.origin.x = game_target_bounds.origin.x +
                (game_target_bounds.size.width - game_target_bounds.size.height) / 2.0f;
            thumbnail_target_bounds.origin.y = game_target_bounds.origin.y;
            thumbnail_target_bounds.size.width = game_target_bounds.size.height;
            thumbnail_target_bounds.size.height = game_target_bounds.size.height;
        } else {
            thumbnail_target_bounds.origin.x = game_target_bounds.origin.x;
            thumbnail_target_bounds.origin.y = game_target_bounds.origin.y +
                (game_target_bounds.size.height - game_target_bounds.size.width) / 2.0f;
            thumbnail_target_bounds.size.width = game_target_bounds.size.width;
            thumbnail_target_bounds.size.height = game_target_bounds.size.width;
        }

        var clip_rect = source_bounds.interpolate (target_bounds, transition.value);
        var game_rect = game_source_bounds.interpolate (target_bounds, transition.value);
        var thumbnail_rect = source_bounds.interpolate (thumbnail_target_bounds, transition.value);

        float window_radius = should_round_corners () ? WINDOW_RADIUS : 0.0f;
        float radius = (float) Adw.lerp (THUMBNAIL_RADIUS, window_radius, transition.value);

        var manager = Adw.StyleManager.get_default ();
        float dim_opacity = manager.dark ? 0.25f : 0.07f;
        Gdk.RGBA rgba = { 0, 0, 0, (float) (dim_opacity * transition.value) };
        snapshot.append_color (rgba, target_bounds);

        Gsk.RoundedRect clip = {};
        clip.init_from_rect (clip_rect, radius);
        snapshot.push_rounded_clip (clip);

        snapshot.append_color ({ 0, 0, 0, 1 }, clip_rect);

        if (transition.value < 0.5) {
            Gsk.RoundedRect thumbnail_clip = {};
            thumbnail_clip.init_from_rect (thumbnail_rect, THUMBNAIL_RADIUS);
            snapshot.push_rounded_clip (thumbnail_clip);

            snapshot.save ();
            snapshot.translate (thumbnail_rect.origin);
            snapshot.scale (
                thumbnail_rect.size.width / source_bounds.size.width,
                thumbnail_rect.size.height / source_bounds.size.height
            );
            thumbnail.snapshot (snapshot);
            snapshot.restore ();

            snapshot.pop ();
        }

        float scale = float.max (
            game_rect.size.width / target_bounds.size.width,
            game_rect.size.height / target_bounds.size.height
        );

        snapshot.push_opacity ((transition.value * 2.0).clamp (0.0, 1.0));
        snapshot.translate (game_rect.origin);
        snapshot.scale (scale, scale);
        snapshot_child (subpage, snapshot);
        snapshot.pop ();

        snapshot.pop ();
    }
}
