// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/app/drey/Highscore/preferences/cores/core-info-page.ui")]
public class Highscore.CoreInfoPage : Adw.NavigationPage {
    [GtkChild]
    private unowned Adw.ActionRow version_row;
    [GtkChild]
    private unowned Adw.ActionRow website_row;
    [GtkChild]
    private unowned Adw.ActionRow donate_row;
    [GtkChild]
    private unowned Adw.ActionRow source_code_row;
    [GtkChild]
    private unowned Adw.ActionRow issues_row;
    [GtkChild]
    private unowned Adw.PreferencesGroup authors_group;
    [GtkChild]
    private unowned Gtk.Label legal_label;
    [GtkChild]
    private unowned Adw.ActionRow view_license_row;
    [GtkChild]
    private unowned Adw.PreferencesRow license_row;
    [GtkChild]
    private unowned Adw.PreferencesGroup platforms_group;

    public Hs.CoreDescriptor core { get; construct; }

    public CoreInfoPage (Hs.CoreDescriptor core) {
        Object (core: core);
    }

    construct {
        if (core.commit != null)
            version_row.subtitle = @"$(core.version) ($(core.commit))";
        else
            version_row.subtitle = core.version;

        setup_link_row (website_row, core.website);
        setup_link_row (donate_row, core.donate);
        setup_link_row (source_code_row, core.source_code);
        setup_link_row (issues_row, core.issues);

        create_platforms ();

        foreach (var author in core.authors) {
            var row = new Adw.ActionRow () {
                title = author.strip (),
            };

            authors_group.add (row);
        }

        if (core.license_text != null) {
            view_license_row.visible = true;
        } else {
            var legal_builder = new StringBuilder ();

            if (core.copyright != null) {
                foreach (var copyright in core.copyright)
                    legal_builder.append_printf ("%s\n", copyright.strip ());

                legal_builder.append_c ('\n');
            }

            if (core.license != null) {
                var license = LicenseUtils.spdx_to_license (core.license);
                var blurb = LicenseUtils.get_blurb (license);

                if (blurb != null)
                    legal_builder.append (blurb);
            }

            legal_label.label = legal_builder.free_and_steal ().strip ();
            license_row.visible = true;
        }
    }

    static construct {
        install_action ("core.copy-version", null, widget => {
            var self = widget as CoreInfoPage;

            self.copy_version ();
        });

        install_action ("core.view-license", null, widget => {
            var self = widget as CoreInfoPage;

            var dialog = new CoreLicenseDialog (self.core);
            dialog.present (self);
        });
    }

    private inline void setup_link_row (Adw.ActionRow row, string? url) {
        if (url != null)
            row.subtitle = url;
        else
            row.visible = false;

        row.activated.connect (() => {
            open_uri.begin (url);
        });
    }

    private async void open_uri (string uri) {
        var launcher = new Gtk.UriLauncher (uri);
        var window = get_root () as Gtk.Window;

        try {
            yield launcher.launch (window, null);
        } catch (Error e) {
            if (e.matches (Gtk.DialogError.quark (), Gtk.DialogError.CANCELLED) ||
                e.matches (Gtk.DialogError.quark (), Gtk.DialogError.DISMISSED)) {
                return;
            }

            critical ("Failed to open URI %s: %s", uri, e.message);

            WidgetUtils.show_toast (this, new Adw.Toast.format (
                _("Failed to open URI: %s"), e.message
            ));
        }
    }

    private void create_platforms () {
        var registry = PlatformRegistry.get_instance ();

        var platforms = new List<Platform> ();

        foreach (var platform in core.get_platforms ())
            platforms.prepend (registry.get_platform (platform));

        platforms.sort (Platform.compare_name);

        foreach (var platform in platforms) {
            var row = new Adw.ActionRow () {
                title = platform.name,
            };

            var icon = new Gtk.Image.from_icon_name (platform.icon_name) {
                pixel_size = 24,
                accessible_role = PRESENTATION,
            };
            row.add_prefix (icon);

            platforms_group.add (row);
        }
    }

    private void copy_version () {
        var clipboard = get_clipboard ();
        clipboard.set_text (version_row.subtitle);

        WidgetUtils.show_toast (this, new Adw.Toast (_("Copied to clipboard")));
    }
}
