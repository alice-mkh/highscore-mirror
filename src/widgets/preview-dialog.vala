// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PreviewDialog : Adw.Dialog {
    private unowned Gtk.Widget? preview;
    private Gdk.Paintable? preview_paintable;

    private Adw.TimedAnimation animation;

    construct {
        var target = new Adw.CallbackAnimationTarget (value => {
            queue_draw ();
        });

        animation = new Adw.TimedAnimation (this, 0, 1, 250, target) {
            easing = EASE,
        };

        animation.done.connect (() => {
            if (animation.value_to < 0.5) {
                preview.remove_css_class ("preview");

                preview = null;
                preview_paintable = null;
            }
        });
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        if (preview == null) {
            base.snapshot (snapshot);
            return;
        }

        Graphene.Matrix matrix = {};
        assert (preview.parent.compute_transform (this, out matrix));

        snapshot.save ();
        snapshot.transform_matrix (matrix);
        preview.parent.snapshot_child (preview, snapshot);
        snapshot.restore ();

        snapshot.push_opacity (1.0 - animation.value);
        base.snapshot (snapshot);
        snapshot.pop ();
    }

    public Gtk.Widget? get_preview () {
        return preview;
    }

    public void start_preview (Gtk.Widget widget) {
        preview = widget;
        preview_paintable = new Gtk.WidgetPaintable (widget);

        preview.add_css_class ("preview");

        preview_paintable.invalidate_size.connect (queue_draw);
        preview_paintable.invalidate_contents.connect (queue_draw);

        animation.pause ();
        animation.value_from = animation.value;
        animation.value_to = 1;
        animation.play ();
    }

    public void stop_preview () {
        animation.pause ();
        animation.value_from = animation.value;
        animation.value_to = 0;
        animation.play ();
    }
}
