// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.Screen : Object {
    public int id { get; construct; }
    public Graphene.Rect? area { get; construct; }

    public Screen (int id, Graphene.Rect? area) {
        Object (id: id, area: area);
    }

    public float get_effective_aspect_ratio (
        float core_aspect_ratio,
        NormalizedOverscan overscan
    ) {
        float width = area.size.width;
        float height = area.size.height;

        return core_aspect_ratio *
               (float) (width - overscan.left - overscan.right) /
               (float) (height - overscan.top - overscan.bottom);
    }
}
