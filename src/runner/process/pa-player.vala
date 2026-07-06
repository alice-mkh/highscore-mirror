public class Highscore.PaPlayer : Object {
    private const int MAX_QUEUE_LENGTH = 10;

    private const int UNDERRUN_DETECTION_DELAY = 10;
    private const int UNDERRUN_DETECTION_RATE = 100;
    private const double UNDERRUN_THRESHOLD = 0.95;

    public signal void underrun ();

    private string game_title;

    private PulseAudio.Simple simple;
    private Mutex player_mutex;
    private Mutex underrun_mutex;

    private uint8 channels;
    private uint32 sample_rate;

    private uint n_batches;
    private uint n_samples;
    private int64 start_time;
    private bool underrun_waiting;

    private bool paused;

    private double volume;

    private struct AudioBatch {
        int16[] samples;
        bool stop;
    }

    private Thread<void> thread;
    private AsyncQueue<AudioBatch?> batch_queue;

    public PaPlayer (string game_title) {
        this.game_title = game_title;

        batch_queue = new AsyncQueue<AudioBatch?> ();
    }

    private void run_audio_thread () {
        while (true) {
            // Some games produce samples faster than we can play them. In that
            // case, play them all at once before continuing
            if (batch_queue.length () > MAX_QUEUE_LENGTH) {
                batch_queue.lock ();

                while (batch_queue.length_unlocked () > 0) {
                    var batch = batch_queue.pop_unlocked ();

                    if (play_batch (batch)) {
                        batch_queue.unlock ();
                        return;
                    }
                }

                batch_queue.unlock ();
                continue;
            }

            underrun_mutex.lock ();

            if (n_batches == 0)
                start_time = get_monotonic_time ();

            underrun_mutex.unlock ();

            var batch = batch_queue.pop ();

            if (play_batch (batch))
                return;

            underrun_mutex.lock ();

            n_batches++;

            if (underrun_waiting) {
                if (n_batches > UNDERRUN_DETECTION_DELAY) {
                    underrun_waiting = false;
                    n_batches = 0;
                    n_samples = 0;
                }

                underrun_mutex.unlock ();

                continue;
            }

            n_samples += batch.samples.length;

            if (n_batches > UNDERRUN_DETECTION_RATE) {
                double seconds_elapsed = (get_monotonic_time () - start_time) / 1000000.0;
                double seconds_played = (double) n_samples / channels / sample_rate;
                double ratio = seconds_played / seconds_elapsed;

                n_batches = 0;
                n_samples = 0;

                underrun_mutex.unlock ();

                if (PERFORMANCE in Debug.get_flags ()) {
                    if (ratio < UNDERRUN_THRESHOLD)
                        message ("Audio buffer underrun: %lf%%", ratio * 100.0);
                    else
                        message ("Audio buffer filled: %lf%%", ratio * 100.0);
                }

                if (ratio < UNDERRUN_THRESHOLD) {
                    Idle.add_once (() => {
                        underrun ();
                    });
                }
            } else {
                underrun_mutex.unlock ();
            }
        }
    }

    private bool play_batch (AudioBatch batch) {
        if (batch.stop)
            return true;

        player_mutex.lock ();
        simple.write (
            batch.samples,
            batch.samples.length * sizeof (int16),
            null
        );
        player_mutex.unlock ();

        return false;
    }

    public void start () {
        underrun_mutex.lock ();
        underrun_waiting = true;
        underrun_mutex.unlock ();

        thread = new Thread<void> (null, run_audio_thread);
    }

    public void stop () {
        AudioBatch batch = { null, true };

        batch_queue.push (batch);

        thread.join ();
    }

    public void setup (uint8 channels, uint32 sample_rate) {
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

        simple = new PulseAudio.Simple (null, null, PLAYBACK, null, game_title,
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

    public void pause () {
        paused = true;

        underrun_mutex.lock ();
        n_batches = 0;
        n_samples = 0;
        underrun_waiting = true;
        underrun_mutex.unlock ();
    }

    public void resume () {
        paused = false;
    }

    public double get_volume () {
        return volume;
    }

    public void add_samples (int16[] samples) {
        if (paused)
            return;

        AudioBatch batch = { samples, false };

        batch_queue.push (batch);

        double sum = 0;

        int n_samples = int.min (100 * channels, samples.length);

        for (int i = 0; i < n_samples; i++)
            sum += ((double) samples[samples.length - i - 1] / (double) int16.MAX);

        volume = ((double) sum / (double) n_samples).abs ();
    }
}
