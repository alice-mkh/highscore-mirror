// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Print {
    private async File select_destination (Game game) throws Error {
        var prints_dir = File.new_build_filename (
            Environment.get_user_special_dir (PICTURES),
            "Highscore",
            _("Prints")
        );

        var current_time = new DateTime.now_local ();
        var time_string = current_time.format ("%Y-%m-%d-%H-%M-%S");
        var file_basename = @"$(game.title) - $time_string.png";

        if (prints_dir.query_exists ()) {
            var info = yield prints_dir.query_info_async (
                FileAttribute.STANDARD_TYPE,
                NONE
            );
            var file_type = info.get_file_type ();

            if (file_type != DIRECTORY) {
                throw new ScreenshotError.NOT_A_DIRECTORY (
                    "Destination is not a folder"
                );
            }
        } else {
            prints_dir.make_directory_with_parents ();
        }

        return FileUtils.get_file_with_unique_name (prints_dir, file_basename);
    }

    public async File save (Game game, Gdk.Texture texture) throws Error {
        var file = yield select_destination (game);

        var downloader = new Gdk.TextureDownloader (texture);
        downloader.set_format (texture.get_format ());

        size_t stride;
        var bytes = downloader.download_bytes (out stride);

        var creator = new Gly.Creator ("image/png");
        creator.add_frame (
            texture.width, texture.height,
            ImageUtils.to_glycin_format (texture.get_format ()),
            bytes
        );

        var image = yield creator.create_async (null);
        var encoded_bytes = image.get_data ();

        yield file.replace_contents_bytes_async (
            encoded_bytes, null, false, REPLACE_DESTINATION, null, null
        );

        return file;
    }
}
