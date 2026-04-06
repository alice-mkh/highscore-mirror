// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/input/preferences-controls-page.ui")]
public class Highscore.PreferencesControlsPage : Adw.NavigationPage {
    [GtkChild]
    private unowned Adw.PreferencesPage contents;

    private Settings settings;

    construct {
        settings = new Settings ("app.drey.Highscore");

        settings.changed["region"].connect (reload);

        reload ();
    }

    private void clear () {
        while (contents.get_group (0) != null)
            contents.remove (contents.get_group (0));
    }

    private void reload () {
        clear ();

        var region = RegionUtils.get_current ();
        var platforms = PlatformRegister.get_instance ().get_all_platforms (region);

        foreach (var platform in platforms) {
            var controller_set = platform.create_controller_set (null, region);

            if (controller_set.platform != platform.platform)
                continue;

            var controllers = controller_set.get_controllers ();

            var group = new Adw.PreferencesGroup () {
                title = platform.get_name (region)
            };

            foreach (var controller in controllers) {
                var row = create_controller_row (platform, controller, region);

                group.add (row);
            }

            contents.add (group);
        }
    }

    private Gtk.Widget create_controller_row (
        Platform platform,
        PlatformController controller,
        Region region
    ) {
        var row = new Adw.ActionRow () {
            title = controller.name,
            activatable = true,
        };

        string? icon_name = controller.icon_name;

        if (icon_name == null)
            icon_name = platform.get_icon_name (region);

        var icon = new Gtk.Image.from_icon_name (icon_name) {
            valign = CENTER
        };
        icon.add_css_class ("controller-icon");

        row.add_prefix (icon);

        var arrow = new Gtk.Image.from_icon_name ("go-next-symbolic");
        row.add_suffix (arrow);

        row.activated.connect (() => {
            var page = new PreferencesControllerPage (platform, controller);

            WidgetUtils.push_page (this, page);
        });

        return row;
    }
}
