// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.AudioPlayer : Object {
    private const int MAX_FRAMES_DELAY = 2;

    public string game_title { get; construct; }
    public double volume { get; set; }
    public bool mute { get; set; }

    private Gst.Pipeline pipeline;
    private Gst.App.Src src;

    private int channels;
    private int sample_rate;
    private int samples_per_frame;

    private bool paused;
    private double level;

    public AudioPlayer (string game_title) {
        Object (game_title: game_title);
    }

    construct {
        try {
            var pipeline_str = """
                appsrc name="src" ! taginject tags="%s=(string)\"%s\"" ! pulsesink name="pulse"
            """.printf (Gst.Tags.TITLE, game_title.escape ());

            pipeline = Gst.parse_launch (pipeline_str) as Gst.Pipeline;
        } catch (Error e) {
            warning (
                "Failed to create pipeline: %s, falling back to autoaudiosink",
                e.message
            );

            try {
                var pipeline_str = """
                    appsrc name="src" ! taginject tags="%s=(string)\"%s\"" ! autoaudiosink
                """.printf (Gst.Tags.TITLE, game_title.escape ());

                pipeline = Gst.parse_launch (pipeline_str) as Gst.Pipeline;
            } catch (Error e) {
                error ("Failed to create pipeline: %s", e.message);
            }
        }

        pipeline.get_bus ().add_watch (Priority.LOW, bus_watch_cb);

        src = pipeline.get_by_name ("src") as Gst.App.Src;
        src.format = TIME;
        src.stream_type = STREAM;
        src.leaky_type = DOWNSTREAM;
        src.block = false;
        src.emit_signals = false;
        src.handle_segment_change = false;

        var volume = pipeline.get_by_interface (typeof (Gst.Audio.StreamVolume));
        if (likely (volume != null)) {
            bind_property ("volume", volume, "volume", SYNC_CREATE);
            bind_property ("mute", volume, "mute", SYNC_CREATE);
        }

        var sink = pipeline.get_by_name ("pulse");
        if (likely (sink != null)) {
            var app_name = Environment.get_application_name ();

            var props = new Gst.Structure ("props",
                "media.name",            typeof (string), game_title,
                "media.title",           typeof (string), game_title,
                "media.role",            typeof (string), "game",
                "application.name",      typeof (string), app_name,
                "application.version",   typeof (string), Config.VERSION,
                "application.id",        typeof (string), Config.APPLICATION_ID,
                "application.icon_name", typeof (string), Config.APPLICATION_ID,
                null
            );

            sink.set ("client-name", app_name, "stream-properties", props, null);
        }
    }

    private bool bus_watch_cb (Gst.Bus bus, Gst.Message message) {
        Error err;
        string debug;

        switch (message.type) {
            case ERROR:
                message.parse_error (out err, out debug);

                critical (
                    "Error from %s: %s (%s)",
                    message.src.name, err.message, debug
                );
                break;
            case WARNING:
                message.parse_warning (out err, out debug);

                warning (
                    "Warning from %s: %s (%s)",
                    message.src.name, err.message, debug
                );
                break;
            default:
                break;
        }

        return Source.CONTINUE;
    }

    public void setup (int channels, int sample_rate, double frame_rate, double speed_factor) {
        if (speed_factor < 0 || speed_factor >= 1)
            speed_factor = 1;

        sample_rate = (int) Math.round (sample_rate * speed_factor);
        frame_rate *= speed_factor;

        int samples_per_frame = (int) Math.round (sample_rate / frame_rate);

        if (likely (channels == this.channels &&
                    sample_rate == this.sample_rate &&
                    samples_per_frame == this.samples_per_frame)) {
            return;
        }

        this.channels = channels;
        this.sample_rate = sample_rate;
        this.samples_per_frame = samples_per_frame;

        var info = new Gst.Audio.Info ();

        Gst.Audio.ChannelPosition[] positions = {};

        switch (channels) {
            case 1:
                positions += Gst.Audio.ChannelPosition.MONO;
                break;
            case 2:
                positions += Gst.Audio.ChannelPosition.FRONT_LEFT;
                positions += Gst.Audio.ChannelPosition.FRONT_RIGHT;
                break;
            default:
                error ("Only up to 2 channels are supported");
        }

        info.set_format (S16, sample_rate, channels, positions);

        src.caps = info.to_caps ();

        src.max_bytes = (int) Math.ceil (
            sizeof (int16) * channels * samples_per_frame * MAX_FRAMES_DELAY
        );

        if (paused)
            pipeline.set_state (PAUSED);
        else
            pipeline.set_state (PLAYING);
    }

    public void pause () {
        if (likely (sample_rate > 0))
            pipeline.set_state (PAUSED);

        paused = true;
    }

    public void resume () {
        paused = false;

        if (likely (sample_rate > 0))
            pipeline.set_state (PLAYING);
    }

    public void stop () {
        src.end_of_stream ();
        pipeline.set_state (NULL);
        pipeline.get_bus ().remove_watch ();
    }

    public double get_level () {
        return level;
    }

    public void add_samples (int16[] samples) {
        if (paused) {
            level = 0;
            return;
        }

        var buffer = new Gst.Buffer.wrapped ((uint8 []) samples);
        src.push_buffer (buffer);

        double sum = 0;

        int n_samples = int.min (100 * channels, samples.length);

        for (int i = 0; i < n_samples; i++)
            sum += ((double) samples[samples.length - i - 1] / (double) int16.MAX);

        level = ((double) sum / (double) n_samples).abs ();
    }
}
