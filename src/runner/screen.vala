// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Screen : Object {
    public enum CursorType {
        DEFAULT,
        CROSSHAIR,
    }

    public int id { get; construct; }
    public Graphene.Rect? area { get; construct; }
    public CursorType cursor { get; set; }

    public Screen (int id, Graphene.Rect? area) {
        Object (id: id, area: area);
    }
}

