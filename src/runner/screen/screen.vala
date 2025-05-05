// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Screen : Object {
    public int id { get; construct; }
    public Graphene.Rect? area { get; construct; }
    public float aspect_ratio { get; construct; }

    public Screen (int id, Graphene.Rect? area, float aspect_ratio = -1) {
        Object (id: id, area: area, aspect_ratio: aspect_ratio);
    }

    public float get_effective_aspect_ratio (
        float core_aspect_ratio,
        NormalizedOverscan overscan
    ) {
        float width, height, aspect;

        if (aspect_ratio >= 0) {
            width = height = 1.0f;
            aspect = aspect_ratio;
        } else {
            width = area.size.width;
            height = area.size.height;
            aspect = core_aspect_ratio;
        }

        return aspect *
               (float) (width - overscan.left - overscan.right) /
               (float) (height - overscan.top - overscan.bottom);
    }
}
