// This file is part of Highscore. License: GPL-3.0-or-later

public abstract class Highscore.ScreenSet : Object {
    public enum Mode {
        DISPLAY,
        THUMBNAIL,
    }

    public const int DEFAULT_SCREEN = 0;

    public signal void layout_changed (bool animate);
    public signal void secondary_layout_changed (bool animate);
    public signal void filter_changed ();
    public signal void filter_platform_changed ();
    public signal void touch_overlay_changed ();

    public Mode mode { get; construct; }

    public ScreenLayout layout { get; set; }
    public ScreenLayout? secondary_layout { get; set; }

    public bool has_placeholder { get; set; }
    public string placeholder_icon_name { get; set; default = ""; }
    public string placeholder_title { get; set; default = ""; }
    public string placeholder_description { get; set; default = ""; }
    public string? placeholder_button_label { get; set; }

    construct {
        layout = new SingleLayout (DEFAULT_SCREEN);
    }

    public virtual Screen[] get_screens () {
        return {
            new Screen (DEFAULT_SCREEN, {{ 0, 0 }, { 1, 1 }})
        };
    }

    public virtual string get_filter_path () {
        return "/app/drey/Highscore/runner/screen/platform-default.glsl";
    }

    public virtual void setup_filter (GLShader shader, int screen_id) {
    }

    public abstract VideoFilterPlatform get_filter_platform ();

    public virtual string? get_effective_touch_overlay_name (string? name) {
        return name;
    }
}
