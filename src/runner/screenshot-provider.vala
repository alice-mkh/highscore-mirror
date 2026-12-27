// This file is part of Highscore. License: GPL-3.0-or-later

public enum Highscore.ScreenshotType {
    UNSCALED,
    FILTERED,
}

public interface Highscore.ScreenshotProvider : Gtk.Widget {
    public abstract Gdk.Texture? get_raw_texture (int which);
    public abstract Gsk.RenderNode? take_screenshot (ScreenshotType type);

    public abstract string? get_screenshot_name ();
}
