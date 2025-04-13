// This file is part of Highscore. License: GPL-3.0-or-later

public interface Highscore.ScreenshotProvider : Object {
    public abstract Gdk.Texture? take_screenshot (ScreenshotType type);

    public abstract string? get_screenshot_name ();
}
