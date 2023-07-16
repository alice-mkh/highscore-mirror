// This file is part of Highscore. License: GPL-3.0-or-later

[GtkTemplate (ui = "/org/gnome/World/Highscore2/window.ui")]
public class Highscore.Window : Adw.ApplicationWindow {
    [GtkChild]
    private unowned Adw.ToolbarView toolbar_view;
    [GtkChild]
    private unowned Adw.Bin platform_area;

    private Core core;
    private CoreView view;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    construct {
        view = new CoreView ();
        toolbar_view.content = view;

        action_set_enabled ("game.reset", false);
        action_set_enabled ("game.save-state", false);
        action_set_enabled ("game.load-state", false);
    }

    static construct {
        install_action ("game.open", null, widget => {
            var self = widget as Window;

            self.open_game.begin ();
        });

        install_action ("game.reset", null, widget => {
            var self = widget as Window;

            self.core.reset ();

            self.platform_area.child = self.create_platform_widget (self.core.platform);
            self.platform_area.visible = self.platform_area.child != null;

            self.view.grab_focus ();
        });

        install_action ("game.save-state", null, widget => {
            var self = widget as Window;

            self.core.save_data ();
            self.core.save_state ();
            self.core.save_screenshot ();
            self.view.grab_focus ();
        });

        install_action ("game.load-state", null, widget => {
            var self = widget as Window;

            self.core.load_state ();
            self.view.grab_focus ();

            self.platform_area.child = self.create_platform_widget (self.core.platform);
            self.platform_area.visible = self.platform_area.child != null;
        });
    }

    private Gtk.Widget? create_platform_widget (Hs.Platform platform) {
        if (platform == NES) {
            var button = new Gtk.ToggleButton () {
                icon_name = "audio-input-microphone-symbolic",
            };

            button.notify["active"].connect (() => {
                var nes_core = core.get_core () as Hs.NesCore;

                if (button.active)
                    nes_core.set_mic_level (LOUD);
                else
                    nes_core.set_mic_level (QUIET);

                view.grab_focus ();
            });

            return button;
        }

        if (platform == FAMICOM_DISK_SYSTEM) {
            var fds_core = core.get_core () as Hs.FdsCore;

            var box = new Gtk.Box (HORIZONTAL, 6);

            var sides_box = new Gtk.Box (HORIZONTAL, 0);
            sides_box.add_css_class ("linked");
            sides_box.add_css_class ("disk-switcher");
            box.append (sides_box);

            uint n_sides = fds_core.get_n_sides ();

            if (n_sides > 1) {
                uint current_side = fds_core.get_side ();
                Gtk.ToggleButton first_button = null;

                for (uint i = 0; i < n_sides; i++) {
                    var label = "";

                    if (n_sides == 2)
                        label = i == 0 ? "A" : "B";
                    else
                        label = "%u%s".printf ((i / 2) + 1, (i % 2 == 0) ? "A" : "B");

                    var button = new Gtk.ToggleButton.with_label (label);

                    if (i == 0)
                        first_button = button;
                    else
                        button.group = first_button;

                    if (i == current_side)
                        button.active = true;

                    button.set_data ("side", i);

                    button.notify["active"].connect (() => {
                        if (!button.active)
                            return;

                        uint side = button.get_data ("side");
                        fds_core.set_side (side);

                        view.grab_focus ();
                    });

                    sides_box.append (button);
                }
            }

            box.append (create_platform_widget (NES));

            return box;
        }

        return null;
    }

    private async void open_game () {
        var dialog = new Gtk.FileDialog ();
        File? file = null;

        var filters = new ListStore (typeof (Gtk.FileFilter));
        var filter = new Gtk.FileFilter ();
        filter.add_mime_type ("application/x-fds-disk");
        filter.add_mime_type ("application/x-gameboy-rom");
        filter.add_mime_type ("application/x-gameboy-color-rom");
        filter.add_mime_type ("application/x-gba-rom");
        filter.add_mime_type ("application/x-gamegear-rom");
        filter.add_mime_type ("application/x-sms-rom");
        filter.add_mime_type ("application/x-nes-rom");
        filter.add_mime_type ("application/x-sg1000-rom");
        filter.name = _("Games");
        filters.append (filter);
        dialog.filters = filters;

        try {
            file = yield dialog.open (this, null);
        } catch (Gtk.DialogError e) {
            return;
        } catch (Error e) {
            critical ("Couldn't open file: %s", e.message);
        }

        if (file == null)
            return;

        if (core != null) {
            core.save_data ();
            core.save_state ();
            core.save_screenshot ();
            core.stop ();
            core = null;
        }

        title = Filename.get_title (file);

        string mime_type = null;

        try {
            var info = yield file.query_info_async (
                FileAttribute.STANDARD_CONTENT_TYPE,
                NONE
            );

            var content_type = info.get_content_type ();
            mime_type = ContentType.get_mime_type (content_type);
        } catch (Error e) {
            critical ("Couldn't query MIME type: %s", e.message);
        }

        Hs.Platform platform;

        if (mime_type == "application/x-fds-disk")
            platform = FAMICOM_DISK_SYSTEM;
        else if (mime_type == "application/x-gameboy-rom")
            platform = GAME_BOY;
        else if (mime_type == "application/x-gba-rom")
            platform = GAME_BOY_ADVANCE;
        else if (mime_type == "application/x-gameboy-color-rom")
            platform = GAME_BOY_COLOR;
        else if (mime_type == "application/x-gamegear-rom")
            platform = GAME_GEAR;
        else if (mime_type == "application/x-sms-rom")
            platform = MASTER_SYSTEM;
        else if (mime_type == "application/x-nes-rom")
            platform = NES;
        else if (mime_type == "application/x-sg1000-rom")
            platform = SG1000;
        else
            platform = Hs.Platform.UNKNOWN;

        string core_name = "";

        switch (platform) {
        case GAME_BOY:
        case GAME_BOY_COLOR:
        case GAME_BOY_ADVANCE:
            core_name = "mgba";
            break;
        case NES:
        case FAMICOM_DISK_SYSTEM:
            core_name = "nestopia";
            break;
        case GAME_GEAR:
        case MASTER_SYSTEM:
        case SG1000:
            core_name = "gearsystem";
            break;
        case UNKNOWN:
        default:
            assert_not_reached ();
        }

        core = new Core (core_name, platform);
        view.core = core;

        core.start (file);
        core.load_state ();

        platform_area.child = create_platform_widget (core.platform);
        platform_area.visible = platform_area.child != null;

        view.grab_focus ();

        action_set_enabled ("game.reset", true);
        action_set_enabled ("game.save-state", true);
        action_set_enabled ("game.load-state", true);
    }

    protected override bool close_request () {
        if (core != null) {
            core.save_data ();
            core.save_state ();
            core.save_screenshot ();
            core.stop ();
        }

        return Gdk.EVENT_PROPAGATE;
    }
}
