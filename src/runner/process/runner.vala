// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.Runner : Object {
    public delegate void AdjustInputStateFunc (Hs.InputState* state);

    public signal void redraw (int which);
    public signal void set_dmabuf (Dmabuf[]? dmabufs);
    public signal void rumble (uint player, double strong_magnitude, double weak_magnitude, uint16 milliseconds);
    public signal void underrun ();
    public signal void power_off ();

    public Hs.Core core { get; construct; }
    public SharedInputBuffer input_buffer { get; construct; }
    public string game_title { get; construct; }

    private SharedVideoBuffer[] video_buffers;

    public bool running { get; private set; }
    public uint current_media { get; set; }

    public bool flipped { get; private set; }

    public Colorburst? state_colorburst { get; set; }

    private FrameSource? frame_source;
    private uint main_loop;

    private Renderer? renderer;

    private PaPlayer player;
    private uint32 sample_rate;
    private uint8 channels;

    private FrontendImpl frontend;

    private List<void*> scheduled_adjusts;

    private double last_volume;
    private int last_frame;
    private int current_buffer;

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

        player = new PaPlayer (game_title);
        player.underrun.connect (() => {
            underrun ();
        });

        scheduled_adjusts = new List<void*> ();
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

        player.start ();

        channels = (uint8) core.get_channels ();
        sample_rate = (uint32) core.get_sample_rate ();
        player.setup (channels, sample_rate);

        frame_source = new FrameSource (
            core.has_internal_frame_clock (), core.get_frame_rate ()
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

        running = false;
    }

    public void reset (bool hard) throws Error {
        core.reset (hard);
    }

    private bool run_frame () {
        if (main_loop == 0)
            return false;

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

        int frame_number = last_frame + 1;

        if (frame_number == SharedVideoBuffer.MAX_FRAME_NUMBER)
            frame_number = 0;

        last_frame = frame_number;

        var video_buffer = video_buffers[current_buffer];

        int next_buffer = (current_buffer + 1) % video_buffers.length;

        if (renderer != null && renderer.end_frame (frame_number, next_buffer)) {
            video_buffer.lock ();
            video_buffer.set_region (core.get_region ());
            video_buffer.set_aspect_ratio (core.get_aspect_ratio ());

            var volume = player.get_volume ();
            video_buffer.set_volume (
                ((last_volume - volume) * 10.0).clamp (-1.0, 1.0)
            );
            last_volume = volume;

            video_buffer.unlock ();

            redraw (current_buffer);
        }

        current_buffer = next_buffer;

        frame_source.set_frame_rate (core.get_frame_rate ());

        uint8 channels = (uint8) core.get_channels ();
        uint32 sample_rate = (uint32) core.get_sample_rate ();

        if (channels != this.channels || sample_rate != this.sample_rate) {
            this.channels = channels;
            this.sample_rate = sample_rate;
            player.setup (channels, sample_rate);
        }

        return true;
    }

    public void pause () {
        if (!running || main_loop == 0)
            return;

        Source.remove (main_loop);
        main_loop = 0;
        frame_source = null;

        core.pause ();
        player.pause ();
    }

    public void resume () {
        if (!running || main_loop > 0)
            return;

        frame_source = new FrameSource (
            core.has_internal_frame_clock (), core.get_frame_rate ()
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

    public SharedVideoBuffer[] get_video_buffers () {
        return video_buffers;
    }
}
