// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.OverflowBinLayout : Gtk.LayoutManager {
    public int target_width { get; set; default = -1; }
    public int target_height { get; set; default = -1; }
    public float xalign { get; set; default = 0.5f; }
    public float yalign { get; set; default = 0.5f; }

    public override Gtk.SizeRequestMode get_request_mode (Gtk.Widget widget) {
        var child = widget.get_first_child ();
        if (child == null)
            return CONSTANT_SIZE;

        return child.get_request_mode ();
    }

    public override void measure (
        Gtk.Widget widget,
        Gtk.Orientation orientation,
        int for_size,
        out int minimum,
        out int natural,
        out int minimum_baseline,
        out int natural_baseline
    ) {
        var child = widget.get_first_child ();
        if (child == null) {
            minimum = natural = 0;
            minimum_baseline = natural_baseline = -1;
            return;
        }

        minimum = 0;

        child.measure (
            orientation, for_size, null, out natural,
            out minimum_baseline, out natural_baseline
        );
    }

    public override void allocate (Gtk.Widget widget, int width, int height, int baseline) {
        var child = widget.get_first_child ();
        if (child == null)
            return;

        if (target_width < 0 && target_height < 0) {
            child.allocate (width, height, baseline, null);
            return;
        }

        if (widget.get_direction () == RTL)
            xalign = 1.0f - xalign;

        var transform = new Gsk.Transform ();
        transform = transform.translate ({
            (float) int.min (width  - target_width,  0) * xalign,
            (float) int.min (height - target_height, 0) * yalign
        });

        child.allocate (
            int.max (width, target_width),
            int.max (height, target_height),
            baseline, transform
        );
    }
}
