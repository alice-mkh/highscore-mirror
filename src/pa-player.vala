public class Highscore.PaPlayer : Object {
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

    public void setup (uint8 channels, uint32 sample_rate) {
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

        buffer.append_vals (samples, samples.length);
    }

    public void run_frame () {
        if (simple == null)
            return;

        // This variable is necessary, otherwise the stolen data is leaked
        var data = buffer.steal ();

        size_t length = data.length * sizeof (int16);
        simple.write (data.steal (), length, null);
    }
}
