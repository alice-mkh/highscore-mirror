// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.ColorCorrectionPreference : Object {
    public delegate string GetValueNameFunc (int value);
    public delegate void BindSettingsFunc (
        Settings settings,
        string key,
        Object obj,
        string prop,
        SettingsBindFlags flags
    );

    public Platform platform { get; construct; }
    public string key { get; construct; }
    public string title { get; construct; }
    public Type value_type { get; construct; }

    private unowned GetValueNameFunc value_name_func;
    private unowned BindSettingsFunc bind_settings_func;

    public ColorCorrectionPreference (
        Platform platform,
        string key,
        string? title,
        Type value_type,
        GetValueNameFunc value_name_func,
        BindSettingsFunc bind_settings_func
    ) {
        Object (
            platform: platform,
            key: key,
            title: title ?? platform.name,
            value_type: value_type
        );

        this.value_name_func = value_name_func;
        this.bind_settings_func = bind_settings_func;
    }

    public string get_value_name (int value) {
        return value_name_func (value);
    }

    public void bind_settings (
        Settings settings,
        Object obj,
        string prop,
        SettingsBindFlags flags
    ) {
        bind_settings_func (settings, key, obj, prop, flags);
    }

    public static uint hash (ColorCorrectionPreference pref) {
        var str = @"$(pref.platform.id).$(pref.key)";

        return str_hash (str);
    }

    public static bool equal (ColorCorrectionPreference a, ColorCorrectionPreference b) {
        return a == b || a.key == b.key;
    }

    public static int compare (ColorCorrectionPreference a, ColorCorrectionPreference b) {
        return a.title.collate (b.title);
    }
}
