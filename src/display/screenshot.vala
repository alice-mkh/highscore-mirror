// This file is part of Highscore. License: GPL-3.0-or-later

public errordomain Highscore.ScreenshotError {
    NOT_A_DIRECTORY,
}

namespace Highscore.Screenshot {
   private File choose_file_automatically (Game game) throws Error {
        var game_title = game.title;
        var platform_name = game.platform.name;
        var current_time = new DateTime.now_local ();
        var time_string = current_time.format ("%Y-%m-%d-%H-%M-%S");
        var file_basename = @"$game_title - $platform_name - $time_string.png";

        var pictures_dir_path = GLib.Environment.get_user_special_dir (UserDirectory.PICTURES);
        var highscore_dir_name = "Highscore";
        var screenshot_dir_name = _("Screenshots");
        var screenshot_dir_path = @"$pictures_dir_path/$highscore_dir_name/$screenshot_dir_name";
        var screenshot_dir = File.new_for_path (screenshot_dir_path);
        if (!screenshot_dir.query_exists ())
            screenshot_dir.make_directory_with_parents ();

        var file_type = screenshot_dir.query_file_type (FileQueryInfoFlags.NOFOLLOW_SYMLINKS);
        if (file_type != FileType.DIRECTORY)
            throw new Highscore.ScreenshotError.NOT_A_DIRECTORY (
                _("Destination is not a folder.")
            );

        return FileUtils.get_file_with_unique_name (screenshot_dir, file_basename);
    }

    private File take_screenshot (GameView view) throws Error {
        var texture = view.take_screenshot ();

        var file = choose_file_automatically (view.game);

        // Screenshot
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
