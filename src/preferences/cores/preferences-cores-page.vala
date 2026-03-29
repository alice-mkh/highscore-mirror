// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/cores/preferences-cores-page.ui")]
public class Highscore.PreferencesCoresPage : PreferencesPage {
    [GtkChild]
    private unowned Adw.NavigationView nav_view;
    [GtkChild]
    private unowned Adw.PreferencesGroup preferred_group;
    [GtkChild]
    private unowned Adw.PreferencesGroup available_group;
    [GtkChild]
    private unowned Adw.PreferencesGroup installed_group;

    private Settings settings;

    construct {
        var register = CoreRegister.get_instance ();
        var cores = register.get_cores ();

        foreach (var core in cores) {
            var row = new Adw.ActionRow () {
                title = core.name,
                activatable = true,
            };

            var image = new Gtk.Image () {
                icon_name = "go-next-symbolic",
            };

            row.add_suffix (image);

            row.activated.connect (() => {
                nav_view.push (new CoreInfoPage (core));
            });

            installed_group.add (row);
        }

        rebuild_preferred ();

        if (FlatpakUtils.is_flatpak ()) {
            var suggested = register.get_suggested_cores ();
            foreach (var suggestion in suggested) {
                var row = new Adw.ActionRow () {
                    title = suggestion.name,
                    activatable = true,
                };

                var image = new Gtk.Image () {
                    icon_name = "adw-external-link-symbolic",
                };

                row.add_suffix (image);

                row.activated.connect (() => {
                    show_extension.begin (suggestion.extension);
                });

                available_group.add (row);
                available_group.visible = true;
            }
        }

        settings = new Settings ("app.drey.Highscore");
        settings.changed["region"].connect (rebuild_preferred);
    }

    private void rebuild_preferred () {
        while (preferred_group.get_row (0) != null)
            preferred_group.remove (preferred_group.get_row (0));

        var core_register = CoreRegister.get_instance ();
        var platform_register = PlatformRegister.get_instance ();
        var region = RegionUtils.get_current ();
        var platforms = platform_register.get_all_platforms (
            region, INCLUDE_ADAPTERS
        );

        foreach (var platform in platforms) {
            var cores = core_register.find_cores_for_platform (platform);
            if (cores.length == 1)
                continue;

            var name = platform.get_name (region);
            var icon_name = platform.get_icon_name (region);

            var icon = new Gtk.Image.from_icon_name (icon_name) {
                pixel_size = 24,
            };

            if (cores.length == 0) {
                var row = new Adw.ActionRow () {
                    title = name,
                };

                row.add_prefix (icon);

                var label = new Gtk.Label (_("Missing"));
                label.ellipsize = END;
                label.add_css_class ("error");
                row.add_suffix (label);

                preferred_group.add (row);
            } else {
                var row = new Adw.ComboRow () {
                    title = name,
                };

                row.add_prefix (icon);

                preferred_group.add (row);

                var list_store = new ListStore (typeof (Hs.CoreDescriptor));

                foreach (var core in cores)
                    list_store.append (core);

                var placeholder_model = new PlaceholderModel (list_store);
                var preferred = core_register.get_preferred_core (platform);

                row.expression = new Gtk.CClosureExpression (
                    typeof (string), null, {}, (Callback) get_core_name, null, null
                );
                row.header_factory = WidgetUtils.create_separator_header_factory ();

                row.model = placeholder_model;
                row.selected = placeholder_model.find_item (
                    preferred, core_find_func
                );

                row.notify["selected"].connect (() => {
                    var item = row.selected_item as PlaceholderModel.Item;

                    if (item.object == null) {
                        core_register.set_preferred_core (platform, null);
                    } else {
                        var core = item.object as Hs.CoreDescriptor;
                        core_register.set_preferred_core (platform, core);
                    }
                });
            }

            preferred_group.visible = true;
        }
    }

    private static string get_core_name (PlaceholderModel.Item item) {
        if (item.is_placeholder)
            return _("Auto");

        var core = item.object as Hs.CoreDescriptor;

        return core.name;
    }

    private static bool core_find_func (Hs.CoreDescriptor? core, Object? object) {
        return object == core;
    }

    private async void show_extension (string extension) {
        var root = get_root ();
        if (root == null)
            return;

        assert (root is Gtk.Window);

        try {
            yield FlatpakUtils.show_extension (root as Gtk.Window, extension);
        } catch (Error e) {
            show_toast (new Adw.Toast.format (
                _("Failed to launch URI: %s"), e.message
            ));
        }
    }

    public override void reset () {
        nav_view.pop_to_tag ("root");
    }
}
