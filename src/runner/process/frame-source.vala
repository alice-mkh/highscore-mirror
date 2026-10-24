// This file is part of Highscore. License: GPL-3.0-or-later

[Compact (opaque = true)]
public class Highscore.FrameSource : Source {
    private bool skip_frame_clock;
    private double frame_rate;
    private double speed_factor;

    private double delay;
    private int64 next_time;
    private double rounding_error;

    public FrameSource (bool skip_frame_clock, double frame_rate, double speed_factor) {
        this.skip_frame_clock = skip_frame_clock;
        this.frame_rate = frame_rate;
        this.speed_factor = speed_factor;

        set_frame_rate (frame_rate);

        set_priority (Priority.DEFAULT_IDLE);
        set_ready_time (0);
        set_name ("HighscoreFrameSource");
    }

    public void set_frame_rate (double frame_rate) {
        delay = 1000000.0 / frame_rate / speed_factor;
    }

    public void set_speed_factor (double speed_factor) {
        this.speed_factor = speed_factor;

        set_frame_rate (frame_rate);
    }

    protected override bool prepare (out int timeout) {
        if (skip_frame_clock || delay < 0) {
            timeout = 0;
            return true;
        }

        int64 delay = next_time - get_monotonic_time ();

        timeout = int.max (0, (int) Math.floor (delay / 1000.0 - 1));

        return delay <= 0;
    }

    protected override bool dispatch (SourceFunc? callback) {
        int64 time = (skip_frame_clock || delay < 0) ? 0 : get_time ();

        if (unlikely (callback == null))
            return Source.REMOVE;

        bool ret = callback ();

        if (skip_frame_clock || delay < 0)
            return ret;

        double delay = Math.round (this.delay);

        rounding_error += (delay - this.delay);
        if (rounding_error >= 1) {
            delay--;
            rounding_error--;
        } else if (rounding_error <= -1) {
            delay++;
            rounding_error++;
        }

        if (next_time == 0 || next_time + delay <= time)
            next_time = time;

        next_time += (int64) delay;
        set_ready_time (next_time);

        return ret;
    }
}
