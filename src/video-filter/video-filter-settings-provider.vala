// This file is part of Highscore. License: GPL-3.0-or-later

public interface Highscore.VideoFilterSettingsProvider : Object {
    [Signal (detailed=true)]
    public signal void filter_changed (string filter);

    public abstract Variant get_filter_settings_values (string filter);
}
