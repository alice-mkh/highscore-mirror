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
    private File select_destination (Game game) throws Error {
        var game_title = game.title;
        var platform_name = game.platform.name;
        var current_time = new DateTime.now_local ();
        var time_string = current_time.format ("%Y-%m-%d-%H-%M-%S");
        var file_basename = @"$game_title - $platform_name - $time_string.png";

        var screenshot_dir_path = Path.build_filename (
            Environment.get_user_special_dir (PICTURES),
            "Highscore",
            _("Screenshots")
        );
        var screenshot_dir = File.new_for_path (screenshot_dir_path);
        if (!screenshot_dir.query_exists ())
            screenshot_dir.make_directory_with_parents ();

        var file_type = screenshot_dir.query_file_type (FileQueryInfoFlags.NOFOLLOW_SYMLINKS);
        if (file_type != FileType.DIRECTORY) {
            throw new ScreenshotError.NOT_A_DIRECTORY (
                "Destination is not a folder"
            );
        }

        return FileUtils.get_file_with_unique_name (screenshot_dir, file_basename);
    }

    private File take_screenshot (Game game, ScreenshotProvider provider, ScreenshotType type) throws Error {
        var texture = provider.take_screenshot (type);
        var file = select_destination (game);

        var downloader = new Gdk.TextureDownloader (texture);
        downloader.set_format (R8G8B8A8);

        size_t rowstride;
        var bytes = downloader.download_bytes (out rowstride);

        var pixbuf = new Gdk.Pixbuf.from_data (
            bytes.get_data (),
            RGB,
            true,
            8,
            texture.width,
            texture.height,
            (int) rowstride
        );

        pixbuf.save (file.get_path (), "png", null);

        return file;
    }
}
