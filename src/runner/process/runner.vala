// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Runner : Object {
    private const int FRAME_TIME_LENGTH = 60;

    public delegate void AdjustInputStateFunc (Hs.InputState* state);

    public signal void redraw (int which);
    public signal void set_dmabuf (Dmabuf[]? dmabufs);
    public signal void rumble (uint player, double strong_magnitude, double weak_magnitude, uint16 milliseconds);
    public signal void power_off ();
    public signal void performance_report (double fps, double target_fps);

    public Hs.Core core { get; construct; }
    public SharedInputBuffer input_buffer { get; construct; }
    public string game_title { get; construct; }

    private SharedVideoBuffer[] video_buffers;

    public bool running { get; private set; }
    public uint current_media { get; set; }

    public bool flipped { get; private set; }

    public Colorburst? state_colorburst { get; set; }

    public double volume { get; set; }
    public bool mute { get; set; }

    private FrameSource? frame_source;
    private uint main_loop;

    private Renderer? renderer;

    private AudioPlayer player;

    private FrontendImpl frontend;

    private List<void*> scheduled_adjusts;

    private double last_audio_level;
    private int last_frame;
    private int current_buffer;

    private int64 last_frame_time;
    private int64[] frame_time_deltas;
    private int frame_time_index;

    private double speed_factor;

    public Runner (
        Hs.Core core,
        SharedVideoBuffer[] video_buffers,
        SharedInputBuffer input_buffer,
        string game_title
    ) {
        Object (
            core: core,
            input_buffer: input_buffer,
            game_title: game_title
        );

        this.video_buffers = video_buffers;
    }

    construct {
        core.bind_property (
            "current-media", this, "current-media", SYNC_CREATE | BIDIRECTIONAL
        );

        frontend = new FrontendImpl (this);
        core.frontend = frontend;

        scheduled_adjusts = new List<void*> ();
        frame_time_deltas = new int64[FRAME_TIME_LENGTH];

        speed_factor = 1;
    }

    ~Runner () {
        stop ();
    }

    public void load_rom (string[] rom_paths, string save_path) throws Error {
        assert (!running);

        core.load_rom (rom_paths, save_path);
    }

    public void start () {
        assert (!running);

        core.start ();

        double frame_rate = core.get_frame_rate ();
        int channels = core.get_channels ();
        int sample_rate = (int) core.get_sample_rate ();

        player = new AudioPlayer (game_title);
        bind_property ("volume", player, "volume", SYNC_CREATE);
        bind_property ("mute",   player, "mute",   SYNC_CREATE);

        player.setup (channels, sample_rate, frame_rate, speed_factor);

        frame_source = new FrameSource (
            core.has_internal_frame_clock (), frame_rate, speed_factor
        );
        frame_source.set_callback (run_frame);
        main_loop = frame_source.attach ();

        running = true;
    }

    public void stop () {
        if (!running)
            return;

        core.stop ();

        if (main_loop > 0) {
            Source.remove (main_loop);
            main_loop = 0;
            frame_source = null;
        }

        player.stop ();
        player = null;

        running = false;
    }

    public void reset (bool hard) throws Error {
        core.reset (hard);
    }

    private bool run_frame () {
        if (unlikely (main_loop == 0))
            return false;

        int64 frame_time = get_monotonic_time ();

        var state = input_buffer.copy_input_state ();

        if (scheduled_adjusts.length () > 0) {
            foreach (var data in scheduled_adjusts) {
                var func = (AdjustInputStateFunc) data;
                func (&state);
            }

            scheduled_adjusts = new List<void*> ();
        }

        if (renderer != null)
            renderer.start_frame (current_buffer);

        core.poll_input (state);
        core.run_frame ();

        int frame_number = (last_frame + 1) % (int) SharedVideoBuffer.MAX_FRAME_NUMBER;

        last_frame = frame_number;

        var video_buffer = video_buffers[current_buffer];

        int next_buffer = (current_buffer + 1) % video_buffers.length;

        if (likely (renderer != null && renderer.end_frame (frame_number, next_buffer))) {
            video_buffer.lock ();
            video_buffer.set_region (core.get_region ());
            video_buffer.set_aspect_ratio (core.get_aspect_ratio ());

            var audio_level = player.get_level ();
            video_buffer.set_audio_level (
                ((last_audio_level - audio_level) * 10.0).clamp (-1.0, 1.0)
            );
            last_audio_level = audio_level;

            video_buffer.unlock ();

            redraw (current_buffer);
        }

        current_buffer = next_buffer;

        double frame_rate = core.get_frame_rate ();
        int channels = core.get_channels ();
        int sample_rate = (int) core.get_sample_rate ();

        frame_source.set_frame_rate (frame_rate);
        player.setup (channels, sample_rate, frame_rate, speed_factor);

        update_frame_time_history (frame_time);
        double average_frame_time = get_frame_time_average ();

        if (unlikely (frame_time_index == 1)) {
            double actual_fps = 1000000.0 / average_frame_time;

            if (speed_factor < 0)
                performance_report (actual_fps, -1);
            else
                performance_report (actual_fps, frame_rate * speed_factor);
        }

        return true;
    }

    private void update_frame_time_history (int64 frame_time) {
        int64 delta;

        if (last_frame_time > 0)
            delta = frame_time - last_frame_time;
        else
            delta = (int) Math.round (1000000.0 / core.get_frame_rate ());

        frame_time_deltas[frame_time_index] = delta;
        frame_time_index = (frame_time_index + 1) % FRAME_TIME_LENGTH;
        last_frame_time = frame_time;
    }

    private void clear_frame_time_history () {
        for (int i = 0; i < FRAME_TIME_LENGTH; i++)
            frame_time_deltas[i] = 0;
    }

    private double get_frame_time_average () {
        double sum = 0;
        int n_frames = 0;

        for (int i = 0; i < FRAME_TIME_LENGTH; i++) {
            if (frame_time_deltas[i] == 0)
                continue;

            sum += frame_time_deltas[i];
            n_frames++;
        }

        return sum / (double) n_frames;
    }

    public void pause () {
        if (!running || main_loop == 0)
            return;

        Source.remove (main_loop);
        main_loop = 0;
        frame_source = null;

        core.pause ();
        player.pause ();

        clear_frame_time_history ();
    }

    public void resume () {
        if (!running || main_loop > 0)
            return;

        frame_source = new FrameSource (
            core.has_internal_frame_clock (), core.get_frame_rate (), speed_factor
        );
        frame_source.set_callback (run_frame);
        main_loop = frame_source.attach ();

        player.resume ();
        core.resume ();
    }

    public File get_save_dir () {
        var data_dir = Environment.get_user_data_dir ();
        var save_dir_path = Path.build_filename (data_dir, "highscore", "saves");

        return File.new_for_path (save_dir_path);
    }

    public void reload_save (string path) throws Error {
        core.reload_save (path);
    }

    public void sync_save () throws Error {
        core.sync_save ();
    }

    public async void save_state (string path) throws Error {
        yield core.save_state (path, null);
    }

    public async void load_state (string path) throws Error {
        yield core.load_state (path, null);
    }

    public Renderer get_renderer () {
        return renderer;
    }

    public void schedule_adjust_input_state (AdjustInputStateFunc func) {
        scheduled_adjusts.append ((void*) func);
    }

    public void play_samples (int16[] samples) {
        player.add_samples (samples);
    }

    public void set_renderer (Renderer renderer) {
        this.renderer = renderer;
    }

    public void set_firmware_path (uint id, string path) {
        core.set_firmware_path (id, path);
    }

    public bool get_firmware_used (uint id) {
        return core.get_firmware_used (id);
    }

    public uint get_media_length () {
        return core.get_media_length ();
    }

    public void set_speed_factor (double speed_factor) {
        this.speed_factor = speed_factor;

        if (frame_source != null)
            frame_source.set_speed_factor (speed_factor);

        core.set_speed_factor (speed_factor);

        double frame_rate = core.get_frame_rate ();
        int channels = core.get_channels ();
        int sample_rate = (int) core.get_sample_rate ();

        player.setup (channels, sample_rate, frame_rate, speed_factor);

        clear_frame_time_history ();
    }

    public SharedVideoBuffer[] get_video_buffers () {
        return video_buffers;
    }

    public void set_settings (double volume, bool mute) {
        this.volume = volume;
        this.mute = mute;
    }
}
