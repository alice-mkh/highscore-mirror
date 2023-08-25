public class Highscore.PaPlayer : Object {
    private PulseAudio.Simple simple;
    private Mutex player_mutex;

    private uint8 channels;
    private uint32 sample_rate;

    private struct AudioBatch {
        int16[] samples;
        bool stop;
    }

    private Thread<void> thread;
    private AsyncQueue<AudioBatch?> batch_queue;

    public PaPlayer () {
        batch_queue = new AsyncQueue<AudioBatch?> ();
    }

    private void run_audio_thread () {
        while (true) {
            var batch = batch_queue.pop ();

            if (batch.stop)
                break;

            player_mutex.lock ();
            simple.write (batch.samples, batch.samples.length * sizeof (int16), null);
            player_mutex.unlock ();
        }
    }


    public void start () {
        thread = new Thread<void> (null, run_audio_thread);
    }

    public void stop () {
        AudioBatch batch = { null, true };

        batch_queue.push (batch);

        thread.join ();
    }

    public void setup (uint8 channels, uint32 sample_rate) {
        if (channels == this.channels && sample_rate == this.sample_rate)
            return;

        player_mutex.lock ();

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

        player_mutex.unlock ();
    }

    public void add_samples (int16[] samples) {
        AudioBatch batch = { samples, false };

        batch_queue.push (batch);
    }
}
