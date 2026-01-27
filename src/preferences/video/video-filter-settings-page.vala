// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/video/video-filter-settings-page.ui")]
public class Highscore.VideoFilterSettingsPage : Adw.NavigationPage {
    private const int MAX_DIGITS = 20;

    public string id { get; construct; }
    public Game? game { get; construct; }

    public bool use_defaults { get; set; }

    public bool show_use_default {
        get {
            return game != null;
        }
    }

    [GtkChild]
    private unowned Adw.PreferencesPage contents;

    private VideoFilterDescription description;
    private Settings settings;

    private HashTable<string, Adw.PreferencesRow> rows;

    private int block_save_settings;

    public VideoFilterSettingsPage (string id, Game? game) {
        Object (id: id, game: game);
    }

    construct {
        var effective = VideoFilterUtils.get_effective_filter (UNKNOWN, id);
        assert (effective != null);
        if (VideoFilterUtils.is_lcd_filter (id))
            effective = "lcd-dummy";

        description = VideoFilterRegister.get_instance ().get_filter (effective);

        if (game != null)
            settings = new GameSettings (game).get_filter_settings (id);
        else
            settings = description.create_gsettings ();

        title = _("%s Settings").printf (description.display_name);
        rows = new HashTable<string, Adw.PreferencesRow> (str_hash, str_equal);

        // Otherwise we inherit "false" from before the game was set
        notify_property ("show-use-default");

        if (show_use_default)
            settings.bind ("defaults", this, "use-defaults", DEFAULT);

        Adw.PreferencesGroup? group = null;

        foreach (var setting in description.get_settings ()) {
            assert (setting != null);

            if (group == null || setting.starts_section) {
                group = new Adw.PreferencesGroup () {
                    title = setting.section_title,
                };

                bind_property (
                    "use-defaults", group, "sensitive", SYNC_CREATE | INVERT_BOOLEAN
                );

                contents.add (group);
            }

            Adw.PreferencesRow row;

            switch (setting.setting_type) {
                case BOOL:
                    row = new Adw.SwitchRow ();
                    row.notify["active"].connect (save_settings);
                    break;
                case FLOAT:
                    var float_setting = setting as VideoFilterSettingFloat;
                    var adjustment = new Gtk.Adjustment (
                        float_setting.default_value,
                        float_setting.minimum,
                        float_setting.maximum,
                        float_setting.step,
                        float_setting.step * 10,
                        0
                    );

                    int digits = get_digits (adjustment);

                    switch (float_setting.presentation) {
                        case SLIDER:
                            row = new SliderRow () {
                                adjustment = adjustment,
                                digits = digits,
                                show_mark = true,
                                mark = adjustment.value,
                            };
                            break;
                        case SPIN_BUTTON:
                            row = new Adw.SpinRow (
                                adjustment,
                                adjustment.step_increment,
                                digits
                            );
                            break;
                        default:
                            assert_not_reached ();
                    }

                    adjustment.notify["value"].connect (save_settings);
                    break;
                case INT:
                    var int_setting = setting as VideoFilterSettingInt;
                    var adjustment = new Gtk.Adjustment (
                        int_setting.default_value,
                        int_setting.minimum,
                        int_setting.maximum,
                        int_setting.step,
                        int_setting.step * 10,
                        0
                    );

                    int digits = get_digits (adjustment);

                    switch (int_setting.presentation) {
                        case SLIDER:
                            row = new SliderRow () {
                                adjustment = adjustment,
                                digits = digits,
                                show_mark = true,
                                mark = adjustment.value,
                            };
                            break;
                        case SPIN_BUTTON:
                            row = new Adw.SpinRow (
                                adjustment,
                                adjustment.step_increment,
                                digits
                            );
                            break;
                        default:
                            assert_not_reached ();
                    }

                    adjustment.notify["value"].connect (save_settings);
                    break;
                case ENUM:
                    var enum_setting = setting as VideoFilterSettingEnum;
                    var model = new Gtk.StringList (enum_setting.value_names);

                    row = new Adw.ComboRow () {
                        model = model,
                    };

                    row.notify["selected"].connect (save_settings);
                    break;
                default:
                    assert_not_reached ();
            }

            row.title = setting.name;
            row.@set ("subtitle", setting.description, null);

            group.add (row);

            rows[setting.uniform] = row;
        }

        settings.changed["settings"].connect (update);

        update ();
    }

    static construct {
        install_action ("filter.reset", null, widget => {
            var self = widget as VideoFilterSettingsPage;

            self.settings.reset ("settings");
        });
    }

    private int get_digits (Gtk.Adjustment adjustment) {
        double step = adjustment.step_increment;
        if (Math.fabs (step) >= 1)
            return 0;

        int digits = ((int) Math.floor (Math.log10 (Math.fabs (step)))).abs ();

        if (digits > MAX_DIGITS)
            return MAX_DIGITS;

        return digits;
    }

    private void update () {
        deserialize (settings.get_value ("settings"));

        action_set_enabled (
            "filter.reset",
            settings.get_user_value ("settings") != null
        );
    }

    private void save_settings () {
        if (block_save_settings > 0)
            return;

        var serialized = serialize ();

        settings.set_value ("settings", serialized);
    }

    private Variant serialize () {
        var settings = description.get_settings ();
        var builder = new VariantBuilder (new VariantType ("a{sv}"));

        foreach (var setting in settings) {
            Variant value;

            switch (setting.setting_type) {
                case BOOL:
                    var row = rows[setting.uniform] as Adw.SwitchRow;
                    value = new Variant.boolean (row.active);
                    break;
                case FLOAT:
                    Gtk.Adjustment adjustment;
                    rows[setting.uniform].get ("adjustment", out adjustment, null);
                    value = new Variant.double (adjustment.value);
                    break;
                case INT:
                    Gtk.Adjustment adjustment;
                    rows[setting.uniform].get ("adjustment", out adjustment, null);
                    value = new Variant.int32 ((int) adjustment.value);
                    break;
                case ENUM:
                    var row = rows[setting.uniform] as Adw.ComboRow;
                    var enum_setting = setting as VideoFilterSettingEnum;
                    var values = enum_setting.values;
                    value = new Variant.string (values[row.selected]);
                    break;
                default:
                    assert_not_reached ();
            }

            builder.add ("{sv}", setting.uniform, value);
        }

        return builder.end ();
    }

    private void deserialize (Variant variant) {
        var iter = variant.iterator ();
        string? key = null;
        Variant? val = null;

        block_save_settings++;

        var leftover_settings = new GenericSet<string> (str_hash, str_equal);

        foreach (var setting in description.get_settings ())
            leftover_settings.add (setting.uniform);

        // Restore settings where we can
        while (iter.next ("{sv}", out key, out val)) {
            var setting = description.get_setting (key);
            if (setting == null)
                continue;

            leftover_settings.remove (setting.uniform);

            switch (setting.setting_type) {
                case BOOL:
                    var row = rows[setting.uniform] as Adw.SwitchRow;
                    row.active = val.get_boolean ();
                    break;
                case FLOAT:
                    Gtk.Adjustment adjustment;
                    rows[setting.uniform].get ("adjustment", out adjustment, null);
                    adjustment.value = val.get_double ();
                    break;
                case INT:
                    Gtk.Adjustment adjustment;
                    rows[setting.uniform].get ("adjustment", out adjustment, null);
                    adjustment.value = val.get_int32 ();
                    break;
                case ENUM:
                    var row = rows[setting.uniform] as Adw.ComboRow;
                    var enum_setting = setting as VideoFilterSettingEnum;
                    int index = enum_setting.find_value_index (val.get_string ());
                    if (index < 0)
                        index = enum_setting.default_value;

                    row.selected = index;
                    break;
                default:
                    assert_not_reached ();
            }
        }

        // Reset the rest of the rows
        foreach (var uniform in leftover_settings.get_values ()) {
            var setting = description.get_setting (uniform);

            switch (setting.setting_type) {
                case BOOL:
                    var row = rows[setting.uniform] as Adw.SwitchRow;
                    var bool_setting = setting as VideoFilterSettingBool;
                    row.active = bool_setting.default_value;
                    break;
                case FLOAT:
                    Gtk.Adjustment adjustment;
                    rows[setting.uniform].get ("adjustment", out adjustment, null);
                    var float_setting = setting as VideoFilterSettingFloat;
                    adjustment.value = float_setting.default_value;
                    break;
                case INT:
                    Gtk.Adjustment adjustment;
                    rows[setting.uniform].get ("adjustment", out adjustment, null);
                    var int_setting = setting as VideoFilterSettingInt;
                    adjustment.value = int_setting.default_value;
                    break;
                case ENUM:
                    var row = rows[setting.uniform] as Adw.ComboRow;
                    var enum_setting = setting as VideoFilterSettingEnum;
                    row.selected = enum_setting.default_value;
                    break;
                default:
                    assert_not_reached ();
            }
        }

        block_save_settings--;
    }
}
