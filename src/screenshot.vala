// This file is part of Highscore. License: GPL-3.0-or-later

namespace Highscore.Screenshot {
    private async void take_screenshot (GameView view) {
        var runner = view.runner;
        var texture = runner.texture;
        bool flipped = runner.flipped;

        var renderer = view.get_native ().get_renderer ();
        var snapshot = new Gtk.Snapshot ();
        if (flipped)
            snapshot.scale (1, -1);

        var screens = runner.get_screens ();
        ScreenLayout? layout;

        if (view.secondary)
            layout = runner.get_secondary_screen_layout ();
        else
            layout = runner.get_screen_layout ();

        assert (layout != null);

        float screenshot_width, screenshot_height;

        layout.measure (
            texture.width, texture.height, screens,
            out screenshot_width, out screenshot_height
        );

        screenshot_width = Math.roundf (screenshot_width);
        screenshot_height = Math.roundf (screenshot_height);

        var layout_result = layout.layout (
            screenshot_width,
            screenshot_height,
            texture.width / (float) texture.height,
            screens
        );

        for (int i = 0; i < screens.length; i++) {
            var screen = screens[i];
            var result = layout_result[i];

            if (!result.visible)
                continue;

            snapshot.save ();

            snapshot.translate ({
                screenshot_width / 2.0f, screenshot_height / 2.0f
            });
            snapshot.rotate (result.angle);
            snapshot.translate ({
                -screenshot_width / 2.0f, -screenshot_height / 2.0f
            });

            snapshot.transform (result.transform);

            Graphene.Rect rect = {
                { 0, 0 }, { result.width, result.height }
            };
            Graphene.Rect texture_rect = rect;

            snapshot.push_clip (rect);

            texture_rect.size.width /= screen.area.size.width;
            texture_rect.size.height /= screen.area.size.height;
            texture_rect.origin.x -= screen.area.origin.x * texture_rect.size.width;
            texture_rect.origin.y -= screen.area.origin.y * texture_rect.size.height;

            var snapshot_func = screen.get_snapshot_func ();
            if (snapshot_func != null)
                snapshot_func (snapshot, texture, NEAREST, texture_rect);
            else
                snapshot.append_scaled_texture (texture, NEAREST, texture_rect);

            snapshot.pop ();
            snapshot.restore ();
        }

        var node = snapshot.free_to_node ();
        var texture2 = renderer.render_texture (
            node, {{ 0, 0 }, { screenshot_width, screenshot_height }}
        );

        var dialog = new Gtk.FileDialog ();
        File? file = null;

        dialog.title = _("Save Screenshot");
        dialog.initial_name = "screenshot.png";

        try {
            file = yield dialog.save (view.get_root () as Gtk.Window, null);
        } catch (Gtk.DialogError e) {
            return;
        } catch (Error e) {
            critical ("Couldn't save screenshot: %s", e.message);
        }

        if (file == null)
            return;

        // Screenshot
        var downloader = new Gdk.TextureDownloader (texture2);
        downloader.set_format (R8G8B8);

        size_t rowstride;
        var bytes = downloader.download_bytes (out rowstride);

        var pixbuf = new Gdk.Pixbuf.from_data (
            bytes.get_data (),
            RGB,
            false,
            8,
            texture2.get_width (),
            texture2.get_height (),
            (int) rowstride
        );

        try {
            pixbuf.save (file.get_path (), "png", null);
        } catch (Error e) {
            critical ("Failed to save screenshot: %s", e.message);
        }
    }
}
