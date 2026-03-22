// This file is part of Highscore. License: GPL-3.0-or-later

public errordomain Highscore.ScreenshotError {
    NOT_A_DIRECTORY,
}

public enum Highscore.ScreenshotType {
    UNSCALED,
    FILTERED,
}

public class Highscore.Screenshot : Object {
    public Game game { get; construct; }
    public ScreenshotType screenshot_type { get; construct; }

    private struct ScreenshotData {
        Gsk.RenderNode node;
        string name;
    }

    private ScreenshotProvider[] providers;
    private Thread<void> thread;
    private Gsk.Renderer renderer;

    private ScreenshotData[] screenshots;
    private DateTime current_time;
    private string game_title;
    private string platform_name;

    public Screenshot (Game game, ScreenshotType type) {
        Object (game: game, screenshot_type: type);
    }

    construct {
        providers = {};
        screenshots = {};

        renderer = new Gsk.CairoRenderer ();

        try {
            renderer.realize_for_display (Gdk.Display.get_default ());
        } catch (Error e) {
            error ("Failed to realize cover thumbnail renderer: %s", e.message);
        }
    }

    ~Screenshot () {
        if (thread != null) {
            thread.join ();
            thread = null;
        }

        renderer.unrealize ();
    }

    public void add_provider (ScreenshotProvider provider) {
        providers += provider;
    }

    private File select_destination (File parent, bool is_dir, string? variant) throws Error {
        var time_string = current_time.format ("%Y-%m-%d-%H-%M-%S");
        var file_basename = @"$game_title - $platform_name - $time_string";

        if (variant != null)
            file_basename = @"$file_basename ($variant)";

        if (!is_dir)
            file_basename = @"$file_basename.png";

        if (parent.query_exists ()) {
            var file_type = parent.query_file_type (NOFOLLOW_SYMLINKS);
            if (file_type != DIRECTORY) {
                throw new ScreenshotError.NOT_A_DIRECTORY (
                    "Destination is not a folder"
                );
            }
        } else {
            parent.make_directory_with_parents ();
        }

        return FileUtils.get_file_with_unique_name (parent, file_basename);
    }

    public void capture () {
        screenshots = {};

        foreach (var provider in providers) {
            var node = provider.take_screenshot (screenshot_type);
            var name = provider.get_screenshot_name ();

            ScreenshotData data = { node, name };

            screenshots += data;
        }

        current_time = new DateTime.now_local ();
        game_title = game.title;
        platform_name = game.platform.get_name (RegionUtils.get_current ());
    }

    public async File save () throws Error {
        File? ret = null;
        Error? error = null;

        thread = new Thread<void> (null, () => {
            Gdk.Texture[] textures = {};

            foreach (var data in screenshots) {
                if (data.node == null) {
                    textures += null;
                    continue;
                }

                var node = data.node;

                var texture = renderer.render_texture (
                    node, node.get_bounds ()
                );

                textures += texture;
            }

            var screenshot_dir_path = Path.build_filename (
                Environment.get_user_special_dir (PICTURES),
                "Highscore",
                _("Screenshots")
            );
            var screenshot_dir = File.new_for_path (screenshot_dir_path);

            try {
                var file = select_destination (
                    screenshot_dir, screenshots.length > 1, null
                );

                for (int i = 0; i < screenshots.length; i++) {
                    var name = screenshots[i].name;
                    var texture = textures[i];

                    uint8[] data = new uint8[texture.width * texture.height * 4];
                    texture.download (data, texture.width * 4);
                    var bytes = new Bytes.take (data);

                    var creator = new Gly.Creator ("image/png");
                    creator.add_frame (
                        texture.width, texture.height,
                        B8G8R8A8_PREMULTIPLIED, bytes
                    );

                    var image = creator.create ();
                    bytes = image.get_data ();

                    File output;

                    if (screenshots.length > 1) {
                        output = select_destination (file, false, name);
                    } else {
                        output = file;
                    }

                    output.replace_contents (
                        bytes.get_data (), null, false,
                        REPLACE_DESTINATION, null, null
                    );
                }

                var mutex = Mutex ();
                var cond = Cond ();

                Idle.add_once (() => {
                    // Ignore secondary screen here; it's fine most of the time and
                    // it's better than not having anything at all
                    var clipboard = Gdk.Display.get_default ().get_clipboard ();
                    clipboard.set_texture (textures[0]);
                    mutex.lock ();
                    cond.broadcast ();
                    mutex.unlock ();
                });

                mutex.lock ();
                cond.wait (mutex);
                mutex.unlock ();

                ret = file;
            } catch (Error e) {
                error = e.copy ();
                ret = null;
            }

            Idle.add (save.callback);
        });

        yield;

        thread = null;

        if (error != null)
            throw error;

        return ret;
    }
}
