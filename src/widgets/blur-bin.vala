// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.BlurBin : Adw.Bin {
    private const int BLUR_TRANSITION_MS = 200;
    private const float DOWNSCALE = 16;
    private const float BLUR_RADIUS = 5;
    private const float SATURATION_VALUE = 1.5f;

    private Gdk.Texture blurred_texture;
    private Adw.TimedAnimation blur_animation;

    public bool blurred { get; set; }

    public int top_inset { get; set; }
    public int bottom_inset { get; set; }
    public int left_inset { get; set; }
    public int right_inset { get; set; }

    construct {
        notify["top-inset"].connect (do_invalidate);
        notify["left-inset"].connect (do_invalidate);
        notify["right-inset"].connect (do_invalidate);
        notify["bottom-inset"].connect (do_invalidate);

        var target = new Adw.CallbackAnimationTarget (queue_draw);
        blur_animation = new Adw.TimedAnimation (this, 0, 1, BLUR_TRANSITION_MS, target) {
            easing = EASE_OUT_CUBIC,
        };

        blur_animation.done.connect (() => {
            if (!blurred) {
                blurred_texture = null;
                queue_draw ();
            }
        });

        notify["blurred"].connect (() => {
            blur_animation.pause ();
            blur_animation.value_from = blur_animation.value;
            blur_animation.value_to = (blurred ? 1 : 0);
            blur_animation.play ();

            queue_draw ();
        });
    }

    private void do_invalidate () {
        blurred_texture = null;
        queue_draw ();
    }

    private Graphene.Matrix get_saturation_matrix (float value) {
        const float R = 0.2126f;
        const float G = 0.7152f;
        const float B = 0.0722f;

        Graphene.Matrix ret = {};

        ret.init_from_float ({
            R + (1 - R) * value, R - R       * value, R - R       * value, 0,
            G - G       * value, G + (1 - G) * value, G - G       * value, 0,
            B - B       * value, B - B       * value, B + (1 - B) * value, 0,
            0,                   0,                   0,                   1
        });

        return ret;
    }

    private inline void append_texture_with_mirroring (
        Gtk.Snapshot snapshot,
        Gdk.Texture texture,
        Graphene.Rect bounds
    ) {
        // Center
        snapshot.append_texture (texture, bounds);

        snapshot.save ();
        // Left
        snapshot.scale (-1, 1);
        snapshot.append_texture (texture, bounds);
        // Top left
        snapshot.scale (1, -1);
        snapshot.append_texture (texture, bounds);
        // Top
        snapshot.scale (-1, 1);
        snapshot.append_texture (texture, bounds);
        snapshot.restore ();

        snapshot.save ();
        snapshot.translate ({ bounds.size.width * 2, 0 });
        // Top right
        snapshot.scale (-1, -1);
        snapshot.append_texture (texture, bounds);
        // Right
        snapshot.scale (1, -1);
        snapshot.append_texture (texture, bounds);
        snapshot.restore ();

        snapshot.save ();
        snapshot.translate ({ bounds.size.width * 2, bounds.size.height * 2 });
        // Bottom right
        snapshot.scale (-1, -1);
        snapshot.append_texture (texture, bounds);
        snapshot.restore ();

        snapshot.save ();
        snapshot.translate ({ 0, bounds.size.height * 2 });
        // Bottom
        snapshot.scale (1, -1);
        snapshot.append_texture (texture, bounds);
        // Bottom left
        snapshot.scale (-1, 1);
        snapshot.append_texture (texture, bounds);
        snapshot.restore ();
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        bool playing = (blur_animation.state == PLAYING);

        if (!blurred && !playing) {
            base.snapshot (snapshot);
            return;
        }

        int w = get_width ();
        int h = get_height ();
        int h_inset = left_inset + right_inset;
        int v_inset = top_inset + bottom_inset;

        if (blurred_texture != null &&
            (blurred_texture.width != w - h_inset ||
            blurred_texture.height != h - v_inset)) {
            blurred_texture = null;
        }

        Graphene.Rect bounds = {{ 0, 0 }, { w - h_inset, h - v_inset }};
        Graphene.Rect scaled_bounds = {
            { 0, 0 },
            {
                Math.floorf (bounds.size.width / DOWNSCALE),
                Math.floorf (bounds.size.height / DOWNSCALE)
            }
        };

        if (blurred_texture == null) {
            var renderer = get_native ().get_renderer ();

            // GTK has a way to do mirrored repeats internally, and does these
            // for backdrop-filter: blur(). We don't, so simulate it by
            // rendering the same texture 9 times

            var snapshot2 = new Gtk.Snapshot ();
            // Downscale the image first, we'll blur that so we get better performance
            snapshot2.scale (1.0f / DOWNSCALE, 1.0f / DOWNSCALE);
            snapshot2.translate ({ -left_inset, -top_inset });
            base.snapshot (snapshot2);
            var node = snapshot2.free_to_node ();

            // This does mean we do offscreen twice, but it works
            var texture = renderer.render_texture (node, scaled_bounds);

            snapshot2 = new Gtk.Snapshot ();

            snapshot2.push_blur (BLUR_RADIUS);
            snapshot2.push_color_matrix (
                get_saturation_matrix (SATURATION_VALUE), Graphene.Vec4.zero ()
            );
            snapshot2.push_clip (scaled_bounds.inset_r (-BLUR_RADIUS, -BLUR_RADIUS));

            append_texture_with_mirroring (snapshot2, texture, scaled_bounds);

            snapshot2.pop ();
            snapshot2.pop ();
            snapshot2.pop ();

            node = snapshot2.free_to_node ();

            blurred_texture = renderer.render_texture (node, scaled_bounds);
        }

        if (playing) {
            snapshot.push_cross_fade (blur_animation.value);
            base.snapshot (snapshot);
            snapshot.pop ();
        }

        Gdk.RGBA black = { 0, 0, 0, 1 };

        if (top_inset > 0) {
            snapshot.append_color (
                black, {{ 0, 0 }, { w, top_inset }}
            );
        }

        if (bottom_inset > 0) {
            snapshot.append_color (
                black, {{ 0, h - bottom_inset }, { w, bottom_inset }}
            );
        }

        if (left_inset > 0) {
            snapshot.append_color (
                black, {{ 0, top_inset }, { left_inset, h - v_inset }}
            );
        }

        if (right_inset > 0) {
            snapshot.append_color (
                black,
                {{ w - right_inset, top_inset }, { right_inset, h - v_inset }}
            );
        }

        snapshot.translate ({ left_inset, top_inset });
        snapshot.append_texture (blurred_texture, bounds);

        if (playing)
            snapshot.pop ();
    }

    public void invalidate () {
        // A compromise for performance, since we resume the game when the
        // fade-out animation starts, not stops
        if (blur_animation.state == PLAYING)
            return;

        do_invalidate ();
    }
}
