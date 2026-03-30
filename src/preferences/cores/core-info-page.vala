// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/cores/core-info-page.ui")]
public class Highscore.CoreInfoPage : Adw.NavigationPage {
    [GtkChild]
    private unowned Adw.ActionRow version_row;
    [GtkChild]
    private unowned Adw.ActionRow website_row;
    [GtkChild]
    private unowned Adw.PreferencesGroup authors_group;
    [GtkChild]
    private unowned Gtk.Label legal_label;
    [GtkChild]
    private unowned Adw.PreferencesGroup platforms_group;

    public Hs.CoreDescriptor core { get; construct; }

    private Settings settings;

    public CoreInfoPage (Hs.CoreDescriptor core) {
        Object (core: core);
    }

    construct {
        if (core.commit != null)
            version_row.subtitle = @"$(core.version) ($(core.commit))";
        else
            version_row.subtitle = core.version;

        var website = core.website;
        if (website != null)
            website_row.subtitle = @"<a href=\"$website\">$website</a>";
        else
            website_row.visible = false;

        rebuild_platforms ();

        settings = new Settings ("app.drey.Highscore");
        settings.changed["region"].connect (rebuild_platforms);

        foreach (var author in core.authors) {
            var row = new Adw.ActionRow () {
                title = author.strip (),
            };

            authors_group.add (row);
        }

        var legal_builder = new StringBuilder ();

        foreach (var copyright in core.copyright)
            legal_builder.append_printf ("%s\n", copyright.strip ());

        if (core.license_text != null) {
            var text = LicenseUtils.format_license (core.license_text);

            legal_builder.append_c ('\n');
            legal_builder.append (text);
        } else if (core.license != null) {
            var license = LicenseUtils.spdx_to_license (core.license);
            var blurb = LicenseUtils.get_blurb (license);

            if (blurb != null) {
                legal_builder.append_c ('\n');
                legal_builder.append (blurb);
            }
        }

        legal_label.label = legal_builder.free_and_steal ().strip ();
    }

    static construct {
        install_action ("version.copy", null, widget => {
            var self = widget as CoreInfoPage;

            self.copy_version ();
        });
    }

    private void rebuild_platforms () {
        while (platforms_group.get_row (0) != null)
            platforms_group.remove (platforms_group.get_row (0));

        var register = PlatformRegister.get_instance ();
        var region = RegionUtils.get_current ();

        var platforms = new List<Platform> ();

        foreach (var platform in core.get_platforms ())
            platforms.prepend (register.get_platform (platform));

        platforms.sort_with_data ((a, b) => Platform.compare_name (a, b, region));

        foreach (var platform in platforms) {
            var name = platform.get_name (region);
            var icon_name = platform.get_icon_name (region);

            var row = new Adw.ActionRow () {
                title = name,
            };

            var icon = new Gtk.Image.from_icon_name (icon_name) {
                pixel_size = 24,
            };
            row.add_prefix (icon);

            platforms_group.add (row);
        }
    }

    private void copy_version () {
        var clipboard = get_clipboard ();
        clipboard.set_text (version_row.subtitle);

        var dialog = get_ancestor (typeof (PreferencesDialog)) as PreferencesDialog;

        assert (dialog != null);

        dialog.add_toast (new Adw.Toast (_("Copied to clipboard")));
    }
}
