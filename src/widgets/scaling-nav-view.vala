// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ScalingNavView : Gtk.Widget {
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

        Graphene.Rect target_bounds = {{ 0, 0 }, { w, h }};

        Graphene.Rect thumbnail_target_bounds = {};

        if (w > h) {
            thumbnail_target_bounds.origin.x = (w - h) / 2.0f;
            thumbnail_target_bounds.origin.y = 0;
            thumbnail_target_bounds.size.width = h;
            thumbnail_target_bounds.size.height = h;
        } else {
            thumbnail_target_bounds.origin.x = 0;
            thumbnail_target_bounds.origin.y = (h - w) / 2.0f;
            thumbnail_target_bounds.size.width = w;
            thumbnail_target_bounds.size.height = w;
        }

        var game_rect = source_bounds.interpolate (target_bounds, transition.value);
        var thumbnail_rect = source_bounds.interpolate (thumbnail_target_bounds, transition.value);

        float window_radius = should_round_corners () ? WINDOW_RADIUS : 0.0f;
        float radius = (float) Adw.lerp (THUMBNAIL_RADIUS, window_radius, transition.value);

        var manager = Adw.StyleManager.get_default ();
        float dim_opacity = manager.dark ? 0.25f : 0.07f;
        Gdk.RGBA rgba = { 0, 0, 0, (float) (dim_opacity * transition.value) };
        snapshot.append_color (rgba, target_bounds);

        Gsk.RoundedRect clip = {};
        clip.init_from_rect (game_rect, radius);
        snapshot.push_rounded_clip (clip);

        snapshot.append_color ({ 0, 0, 0, 1 }, game_rect);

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

        float game_scale = float.max (
            game_rect.size.width / target_bounds.size.width,
            game_rect.size.height / target_bounds.size.height
        );

        snapshot.push_opacity ((transition.value * 2.0).clamp (0.0, 1.0));
        snapshot.translate (game_rect.origin);
        snapshot.translate ({
            (game_rect.size.width - target_bounds.size.width * game_scale) / 2.0f,
            (game_rect.size.height - target_bounds.size.height * game_scale) / 2.0f
        });
        snapshot.scale (game_scale, game_scale);
        snapshot_child (subpage, snapshot);
        snapshot.pop ();

        snapshot.pop ();
    }
}
