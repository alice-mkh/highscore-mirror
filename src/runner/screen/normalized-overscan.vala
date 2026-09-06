// This file is part of Highscore. License: GPL-3.0-or-later

internal struct Highscore.NormalizedOverscan {
    public float top;
    public float bottom;
    public float left;
    public float right;

    public NormalizedOverscan (Hs.Border overscan, int width, int height) {
        top    = (float) overscan.top    / (float) height;
        bottom = (float) overscan.bottom / (float) height;
        left   = (float) overscan.left   / (float) width;
        right  = (float) overscan.right  / (float) width;
    }

    public NormalizedOverscan.empty () {
        top = bottom = left = bottom = 0;
    }
}
