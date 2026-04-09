// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.BlurBin : Adw.Bin {
    private const int BLUR_TRANSITION_MS = 200;
    private const float DOWNSCALE = 32;
    private const float BLUR_RADIUS = 5;
    private const float SATURATION_VALUE = 1.5f;
    private const float NOISE_OPACITY = 0.025f;
    private const int NOISE_WIDTH = 256;
    private const int NOISE_HEIGHT = 256;

    private Gdk.Texture blurred_texture;
    private Gdk.Texture noise_texture;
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

        noise_texture = create_noise_texture (NOISE_WIDTH, NOISE_HEIGHT);
    }

    private Gdk.Texture create_noise_texture (int w, int h) {
        uint8[] data = new uint8[w * h * 2];

        // Make sure it's deterministic
        Random.set_seed (1);

        for (int x = 0; x < w; x++) {
            for (int y = 0; y < h; y++) {
                // White noise
                int color = Random.int_range (0, 512);
                uint8 value = (uint8) (color >= 256 ? color - 256 : 256 - color);

                data[(y * w + x) * 2 + 0] = (uint8) (color >> 1);
                data[(y * w + x) * 2 + 1] = value;
            }
        }

        return new Gdk.MemoryTexture (w, h, G8A8_PREMULTIPLIED, new Bytes.take (data), w * 2);
    }

    private void do_invalidate () {
        blurred_texture = null;
        queue_draw ();
    }

    private inline void append_texture_with_mirroring (
        Gtk.Snapshot snapshot,
        Gdk.Texture texture,
        Graphene.Rect bounds
    ) {
        // GTK has a way to do mirrored repeats internally, and does these
        // for backdrop-filter: blur(). We don't, so simulate it by
        // rendering the same texture 9 times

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
            (blurred_texture.width != w ||
            blurred_texture.height != h)) {
            blurred_texture = null;
        }

        Graphene.Rect full_bounds = {{ 0, 0 }, { w, h }};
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
                MathUtils.get_saturation_matrix (SATURATION_VALUE),
                Graphene.Vec4.zero ()
            );
            snapshot2.push_clip (scaled_bounds.inset_r (-BLUR_RADIUS, -BLUR_RADIUS));

            append_texture_with_mirroring (snapshot2, texture, scaled_bounds);

            snapshot2.pop ();
            snapshot2.pop ();
            snapshot2.pop ();

            node = snapshot2.free_to_node ();

            texture = renderer.render_texture (node, scaled_bounds);

            snapshot2 = new Gtk.Snapshot ();

            Gdk.RGBA black = { 0, 0, 0, 1 };

            if (top_inset > 0) {
                snapshot2.append_color (
                    black, {{ 0, 0 }, { w, top_inset }}
                );
            }

            if (bottom_inset > 0) {
                snapshot2.append_color (
                    black, {{ 0, h - bottom_inset }, { w, bottom_inset }}
                );
            }

            if (left_inset > 0) {
                snapshot2.append_color (
                    black, {{ 0, top_inset }, { left_inset, h - v_inset }}
                );
            }

            if (right_inset > 0) {
                snapshot2.append_color (
                    black,
                    {{ w - right_inset, top_inset }, { right_inset, h - v_inset }}
                );
            }

            snapshot2.translate ({ left_inset, top_inset });
            snapshot2.append_texture (texture, bounds);

            Graphene.Rect noise_bounds = {{ 0, 0 }, { noise_texture.width, noise_texture.height }};

            snapshot2.push_repeat (bounds, noise_bounds);
            snapshot2.push_opacity (NOISE_OPACITY);
            snapshot2.append_texture (noise_texture, noise_bounds);
            snapshot2.pop ();
            snapshot2.pop ();

            node = snapshot2.free_to_node ();

            blurred_texture = renderer.render_texture (node, full_bounds);
        }

        if (playing) {
            base.snapshot (snapshot);
            snapshot.push_opacity (blur_animation.value);
        }

        snapshot.append_texture (blurred_texture, full_bounds);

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
