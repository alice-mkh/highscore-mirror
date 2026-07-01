// This file is part of Highscore. License: GPL-3.0-or-later

public struct Highscore.Colorburst {
    double cycle_length;
    double line_offset;
    double frame_offset;

    public bool is_grayscale () {
        return cycle_length < -0.25;
    }
}
