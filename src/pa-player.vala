public class Highscore.PaPlayer : Object {
    private double _sample_rate;
    public double sample_rate {
        get { return _sample_rate; }
        set {
            if (sample_rate == value)
                return;

            _sample_rate = value;

            refresh_player ();
        }
    }

    private PulseAudio.Simple simple;
    private Samplerate.SRC src;

    private Array<int16> buffer;

    public PaPlayer () {
        int src_error;

        src = new Samplerate.SRC (SRC_SINC_BEST_QUALITY, 2, out src_error);

        if (src == null) {
            error ("Couldn't set up libsamplerate: %s",
                   Samplerate.SRC.strerror (src_error));
        }

        buffer = new Array<int16> ();
    }

    private void refresh_player () {
        int error;

        var sample_spec = PulseAudio.SampleSpec() {
            format = S16NE,
            rate = (uint32) sample_rate,
            channels = 2,
        };

        simple = new PulseAudio.Simple (null, null, PLAYBACK, null, "",
                                        sample_spec, null, null, out error);

        if (simple == null) {
            if (error != PulseAudio.Error.CONNECTIONREFUSED)
                warning ("No PulseAudio connection, audio will not work");
            else
                critical ("Failed to create audio player: %s",
                          PulseAudio.strerror (error));
        }
    }

    public void add_samples (int16[] samples) {
        if (simple == null)
            return;

        buffer.append_vals (samples, samples.length);
    }

    public void run_frame () {
        if (simple == null)
            return;

        size_t length = buffer.length * sizeof (int16);
        simple.write (buffer.steal (), length, null);
    }
}
