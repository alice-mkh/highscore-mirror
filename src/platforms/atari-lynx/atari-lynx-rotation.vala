// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.AtariLynx.Rotation {
    NONE,
    LEFT,  // clockwise
    RIGHT; // counterclockwise

    public string to_string () {
        switch (this) {
            case NONE:
                return "none";
            case LEFT:
                return "left";
            case RIGHT:
                return "right";
            default:
                assert_not_reached ();
        }
    }

    public static Rotation? from_string (string str) {
        if (str == "none")
            return NONE;
        if (str == "left")
            return LEFT;
        if (str == "right")
            return RIGHT;

        return null;
    }
}
