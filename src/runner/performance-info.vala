// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PerformanceInfo : Object {
    public double fps { get; construct; }
    public double target_fps { get; construct; }

    public PerformanceInfo (double fps, double target_fps) {
        Object (fps: fps, target_fps: target_fps);
    }
}
