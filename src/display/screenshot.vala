// This file is part of Highscore. License: GPL-3.0-or-later

public errordomain Highscore.ScreenshotError {
    NOT_A_DIRECTORY,
}

public enum Highscore.ScreenshotType {
    RAW,
    UNSCALED,
    FILTERED,
}

namespace Highscore.Screenshot {
    private File select_destination (
        DateTime current_time,
        Game game,
        File parent,
        bool is_dir,
        string? variant
    ) throws Error {
        var game_title = game.title;
        var platform_name = game.platform.name;
        var time_string = current_time.format ("%Y-%m-%d-%H-%M-%S");
        var file_basename = @"$game_title - $platform_name - $time_string";

        if (variant != null)
            file_basename = @"$file_basename ($variant)";

        if (!is_dir)
            file_basename = @"$file_basename.png";

        if (parent.query_exists ()) {
            var file_type = parent.query_file_type (FileQueryInfoFlags.NOFOLLOW_SYMLINKS);
            if (file_type != FileType.DIRECTORY) {
                throw new ScreenshotError.NOT_A_DIRECTORY (
                    "Destination is not a folder"
                );
            }
        } else {
            parent.make_directory_with_parents ();
        }

        return FileUtils.get_file_with_unique_name (parent, file_basename);
    }

    private async File take_screenshot (Game game, ScreenshotProvider[] providers, ScreenshotType type) throws Error {
        Gdk.Texture[] textures = {};
        var current_time = new DateTime.now_local ();

        // Take screenshots immediately, we'll process them once everything is there
        foreach (var provider in providers)
            textures += provider.take_screenshot (type);

        var screenshot_dir_path = Path.build_filename (
            Environment.get_user_special_dir (PICTURES),
            "Highscore",
            _("Screenshots")
        );
        var screenshot_dir = File.new_for_path (screenshot_dir_path);

        var file = select_destination (
            current_time, game, screenshot_dir, providers.length > 1, null
        );

        for (int i = 0; i < providers.length; i++) {
            var name = providers[i].get_screenshot_name ();
            var texture = textures[i];

            var creator = new Gly.Creator ("image/png");

            uint8[] data = new uint8[texture.width * texture.height * 4];
            texture.download (data, texture.width * 4);
            var bytes = new Bytes.take (data);

            // FIXME: we get R8G8B8A8_PREMULTIPLIED instead of B8G8R8A8_PREMULTIPLIED
            // var format = ImageUtils.gly_memory_format_from_gdk (texture.get_format ());
            var format = Gly.MemoryFormat.B8G8R8A8_PREMULTIPLIED;
            creator.add_frame (texture.width, texture.height, format, bytes);

            var image = creator.create ();
            bytes = image.get_data ();

            File output;

            if (providers.length > 1) {
                output = select_destination (
                    current_time, game, file, false, name
                );
            } else {
                output = file;
            }

            yield output.replace_contents_bytes_async (
                bytes, null, false, REPLACE_DESTINATION, null, null
            );
        }

        // Ignore secondary screen here; it's fine most of the time and
        // it's better than not having anything at all
        var clipboard = Gdk.Display.get_default ().get_clipboard ();
        clipboard.set_texture (textures[0]);

        return file;
    }
}
