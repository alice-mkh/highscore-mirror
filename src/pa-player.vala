public class Highscore.PaPlayer : Object {
    private PulseAudio.Simple simple;
    private Samplerate.SRC src;

    private Array<int16> buffer;

    private uint8 channels;
    private uint32 sample_rate;

    private Mutex buffer_mutex;

    public PaPlayer () {
        int src_error;

        src = new Samplerate.SRC (SRC_SINC_BEST_QUALITY, 2, out src_error);

        if (src == null) {
            error ("Couldn't set up libsamplerate: %s",
                   Samplerate.SRC.strerror (src_error));
        }

        buffer = new Array<int16> ();
    }

    public void setup (uint8 channels, uint32 sample_rate) {
        if (channels == this.channels && sample_rate == this.sample_rate)
            return;

        if (simple != null) {
            simple.drain ();
            simple = null;
        }

        this.channels = channels;
        this.sample_rate = sample_rate;

        int error;

        var sample_spec = PulseAudio.SampleSpec () {
            format = S16NE,
            rate = sample_rate,
            channels = channels,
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

        buffer_mutex.lock ();
        buffer.append_vals (samples, samples.length);
        buffer_mutex.unlock ();
    }

    public void run_frame () {
        if (simple == null)
            return;

        if (buffer.length == 0)
            return;

        buffer_mutex.lock ();
        size_t length = buffer.length * sizeof (int16);

        // This variable is necessary, otherwise the stolen data is leaked
        var data = buffer.steal ();
        simple.write (data, length, null);
        buffer_mutex.unlock ();
    }
}
