// This file is part of Highscore. License: GPL-3.0-or-later

// Vala and AdwAnimation port of GtkRevealer with unused transitions and the
// broken handling of reduced motion removed
// Source: https://gitlab.gnome.org/GNOME/gtk/-/blob/f7f8a1ff05bbfa0aad3fe453e3e13cde8a40710d/gtk/gtkrevealer.c

/* -*- Mode: C; tab-width: 8; indent-tabs-mode: nil; c-basic-offset: 2 -*- */
/*
 * Copyright 2013, 2015 Red Hat, Inc.
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU Lesser General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or (at your
 * option) any later version.
 *
 * This program is distributed in the hope that it will be useful, but
 * WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY
 * or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU Lesser General Public
 * License for more details.
 *
 * You should have received a copy of the GNU Lesser General Public License
 * along with this program; if not, write to the Free Software Foundation,
 * Inc., 51 Franklin St, Fifth Floor, Boston, MA  02110-1301  USA
 *
 * Author: Alexander Larsson <alexl@redhat.com>
 *         Carlos Soriano <csoriano@gnome.org>
 */

public class Highscore.SpringRevealer : Gtk.Widget {
    public enum TransitionType {
        NONE,
        CROSSFADE,
        SLIDE_RIGHT,
        SLIDE_LEFT,
        SLIDE_UP,
        SLIDE_DOWN,
        FADE_SLIDE_RIGHT,
        FADE_SLIDE_LEFT,
        FADE_SLIDE_UP,
        FADE_SLIDE_DOWN;

        public bool is_fading () {
            switch (this) {
                case CROSSFADE:
                case FADE_SLIDE_RIGHT:
                case FADE_SLIDE_LEFT:
                case FADE_SLIDE_UP:
                case FADE_SLIDE_DOWN:
                    return true;

                default:
                    return false;
            }
        }
    }

    private Gtk.Widget _child;
    public Gtk.Widget child {
        get { return _child; }
        set {
            if (child == value)
                return;

            if (child != null) {
                child.set_child_visible (true);
                child.unparent ();
            }

            _child = value;

            if (child != null) {
                child.set_child_visible (child_revealed);
                child.set_parent (this);
            }

            queue_resize ();
        }
    }

    public TransitionType transition_type { get; set; default = SLIDE_DOWN; }
    public double transition_damping { get; set; default = 0.75; }
    public double transition_stiffness { get; set; default = 300; }
    public bool transition_clamp { get; set; }

    private bool _reveal_child;
    public bool reveal_child {
        get { return _reveal_child; }
        set {
            if (reveal_child == value)
                return;

            _reveal_child = value;

            animation.pause ();
            animation.value_from = animation.value;
            animation.value_to = reveal_child ? 1 : 0;

            if (child != null && transition_type != NONE)
                animation.play ();
            else
                animation.skip ();
        }
    }

    public bool child_revealed { get; private set; }

    private Adw.SpringAnimation animation;

    construct {
        animation = new Adw.SpringAnimation (
            this, 0, 1,
            new Adw.SpringParams (
                transition_damping, 1, transition_stiffness
            ),
            new Adw.CallbackAnimationTarget (animation_cb)
        );

        bind_property ("transition-clamp", animation, "clamp", SYNC_CREATE);

        animation.done.connect (animation_done_cb);

        notify["transition-type"].connect (queue_resize);
        notify["transition-stiffness"].connect (update_spring);
    }

    private void update_spring () {
        animation.spring_params = new Adw.SpringParams (
            transition_damping, 1, transition_stiffness
        );
    }

    private void animation_cb (double value) {
        if (child == null)
            return;

        var transition = get_effective_transition ();

        if (value > 0.0 && !child.get_child_visible ()) {
            child.set_child_visible (true);
            queue_allocate ();
        }

        if (transition == CROSSFADE)
            queue_draw ();
        else
            queue_resize ();
    }

    private void animation_done_cb () {
        bool revealed = animation.value > 0.5;

        child_revealed = revealed;

        if (!revealed && child != null) {
            child.set_child_visible (false);
            queue_allocate ();
        }
    }

    static construct {
        set_css_name ("revealer");
        set_accessible_role (GROUP);
    }

    private TransitionType get_effective_transition () {
        if (get_direction () == RTL) {
            if (transition_type == SLIDE_LEFT)
                return SLIDE_RIGHT;
            if (transition_type == SLIDE_RIGHT)
                return SLIDE_LEFT;
            if (transition_type == FADE_SLIDE_LEFT)
                return FADE_SLIDE_RIGHT;
            if (transition_type == FADE_SLIDE_RIGHT)
                return FADE_SLIDE_LEFT;
        }

        return transition_type;
    }

    private double get_child_size_scale (Gtk.Orientation orientation) {
        switch (get_effective_transition ()) {
            case SLIDE_LEFT:
            case SLIDE_RIGHT:
            case FADE_SLIDE_LEFT:
            case FADE_SLIDE_RIGHT:
                return (orientation == HORIZONTAL) ? animation.value : 1;

            case SLIDE_UP:
            case SLIDE_DOWN:
            case FADE_SLIDE_UP:
            case FADE_SLIDE_DOWN:
                return (orientation == VERTICAL) ? animation.value : 1;

            case NONE:
            case CROSSFADE:
                return 1;

            default:
                assert_not_reached ();
        }
    }

    protected override void dispose () {
        if (_child != null) {
            _child.unparent ();
            _child = null;
        }

        base.dispose ();
    }

    protected override void compute_expand_internal (out bool hexpand_p, out bool vexpand_p) {
        if (child != null) {
            hexpand_p = child.compute_expand (HORIZONTAL);
            vexpand_p = child.compute_expand (VERTICAL);
        } else {
            hexpand_p = vexpand_p = false;
        }
    }

    protected override Gtk.SizeRequestMode get_request_mode () {
        if (child != null)
            return child.get_request_mode ();

        return CONSTANT_SIZE;
    }

    protected override void measure (
        Gtk.Orientation orientation,
        int for_size,
        out int minimum,
        out int natural,
        out int minimum_baseline,
        out int natural_baseline
    ) {
        if (child == null || !child.should_layout ()) {
            minimum = natural = 0;
            minimum_baseline = natural_baseline = -1;
            return;
        }

        double scale, opposite_scale;

        if (orientation == HORIZONTAL) {
            scale = get_child_size_scale (HORIZONTAL);
            opposite_scale = get_child_size_scale (VERTICAL);
        } else {
            scale = get_child_size_scale (VERTICAL);
            opposite_scale = get_child_size_scale (HORIZONTAL);
        }

        scale = double.max (scale, 0.0);
        opposite_scale = double.max (opposite_scale, 0.0);

        if (scale == 0) {
            minimum = natural = 0;
            minimum_baseline = natural_baseline = -1;
            return;
        } else if (opposite_scale == 0) {
            for_size = -1;
        } else if (for_size >= 0) {
            int d = (int) Math.floor (for_size / opposite_scale);
            for_size = int.min (int.MAX, d);
        }

        child.measure (orientation, for_size, out minimum, out natural, null, null);

        minimum = (int) Math.ceil (minimum * scale);
        natural = (int) Math.ceil (natural * scale);

        minimum_baseline = natural_baseline = -1;
    }

    protected override void size_allocate (int width, int height, int baseline) {
        if (child == null || !child.should_layout () || !child.get_child_visible ())
            return;

        if (animation.state != PLAYING) {
            child.allocate (width, height, baseline, null);
            return;
        }

        double hscale = get_child_size_scale (HORIZONTAL);
        double vscale = get_child_size_scale (VERTICAL);

        if (hscale <= 0 || vscale <= 0)
            return;

        int child_width, child_height, overflow = 0;

        if (hscale != 1.0) {
            int min, nat;
            assert (vscale == 1.0);
            child.measure (HORIZONTAL, height, out min, out nat, null, null);

            if ((int) Math.ceil (nat * hscale) == width) {
                child_width = nat;
            } else if ((int) Math.ceil (min * hscale) == width) {
                child_width = min;
            } else if (hscale > 1.0) {
                int d = (int) Math.floor (width * hscale);
                child_width = width;
                overflow = int.min (d, int.MAX) - width;
            } else {
                int d = (int) Math.floor (width / hscale);
                child_width = int.min (d, int.MAX);
            }

            child_height = height;
        } else if (vscale != 1.0) {
            int min, nat;
            assert (hscale == 1.0);
            child.measure (VERTICAL, width, out min, out nat, null, null);

            if ((int) Math.ceil (nat * vscale) == height) {
                child_height = nat;
            } else if ((int) Math.ceil (min * vscale) == height) {
                child_height = min;
            } else if (vscale > 1.0) {
                int d = (int) Math.floor (height * vscale);
                child_height = height;
                overflow = int.min (d, int.MAX) - height;
            } else {
                int d = (int) Math.floor (height / vscale);
                child_height = int.min (d, int.MAX);
            }

            child_width = width;
        } else {
            child_width = width;
            child_height = height;
        }

        Gsk.Transform transform = null;

        switch (get_effective_transition ()) {
            case SLIDE_LEFT:
            case FADE_SLIDE_LEFT:
                transform = transform.translate ({ -overflow, 0 });
                break;

            case SLIDE_RIGHT:
            case FADE_SLIDE_RIGHT:
                transform = transform.translate ({ width - child_width + overflow, 0 });
                break;

            case SLIDE_UP:
            case FADE_SLIDE_UP:
                transform = transform.translate ({ 0, -overflow });
                break;

            case SLIDE_DOWN:
            case FADE_SLIDE_DOWN:
                transform = transform.translate ({ 0, height - child_height + overflow });
                break;

            default:
                break;
        }

        child.allocate (child_width, child_height, -1, transform);
   }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (child == null || !child.should_layout () || !child.get_child_visible ())
            return;

        bool is_fade = animation.state == PLAYING && transition_type.is_fading ();

        if (is_fade)
            snapshot.push_opacity (animation.value.clamp (0, 1));

        snapshot_child (child, snapshot);

        if (is_fade)
            snapshot.pop ();
    }
}
