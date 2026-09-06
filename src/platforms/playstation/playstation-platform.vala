// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.PlayStation.Platform : Highscore.Platform {
    construct {
        platform = PLAYSTATION;
        id = "playstation";
        name = _("PlayStation");
        icon_name = "platform-playstation-symbolic";
        mime_types = { "application/x-cue", "application/x-mame-chd" };
        extensions = { "bin+cue", "bin+cue+sbi", "chd" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.PLAYSTATION;
    }

#if APP
    public override Highscore.ControllerFactory create_controller_factory (Game? game) {
        return new ControllerFactory (game);
    }

    public override Highscore.FirmwareList? create_firmware_list () {
        return new FirmwareList ();
    }

    public override GameMetadata? create_metadata () {
        return new Metadata.empty ();
    }

    public override GameParser create_parser (File file) {
        return new Parser (this, file);
    }

    public override PlatformProperties? create_properties (Game game) {
        return new Properties (game);
    }

    public override Highscore.RunnerDelegate create_runner_delegate (Runner runner) {
        return new RunnerDelegate (runner);
    }

    public override async Object? create_proxy (DBusConnection connection, string path) throws Error {
        return yield connection.get_proxy<Proxy> (null, path);
    }

    public override Highscore.Controller[] get_available_controllers (Game game) {
        var metadata = game.metadata as Metadata;
        var controller_flags = Overrides.get_controllers (metadata.disc_id);
        bool is_digital = DIGITAL in controller_flags;
        bool is_analog = ANALOG in controller_flags;
        bool is_dualshock = DUALSHOCK in controller_flags;

        var factory = create_controller_factory (game);
        Highscore.Controller[] ret = {};

        if (is_digital && (is_dualshock || is_analog)) {
            ret += factory.create_controller ("playstation", null, 0);
            ret += factory.create_controller ("playstation-dualshock", null, 0);
        } else if (is_digital) {
            ret += factory.create_controller ("playstation", null, 0);
        } else {
            ret += factory.create_controller ("playstation-dualshock", null, 0);
        }

        return ret;
    }

    public override string? get_effective_controller (Game game) {
        var metadata = game.metadata as Metadata;
        var controller_flags = Overrides.get_controllers (metadata.disc_id);
        bool is_digital = DIGITAL in controller_flags;
        bool is_analog = ANALOG in controller_flags;
        bool is_dualshock = DUALSHOCK in controller_flags;

        if (is_digital && (is_dualshock || is_analog)) {
            var settings = game.get_settings ().get_platform (PLAYSTATION);

            var analog_mode = (AnalogMode) settings.get_enum ("analog-mode");

            switch (analog_mode) {
                case DIGITAL:
                    return "playstation";
                case ANALOG:
                    return "playstation-dualshock";
                case AUTO:
                    var manager = InputDeviceManager.get_instance ();
                    if (manager.get_prefers_analog_sticks (0))
                        return "playstation-dualshock";
                    else
                        return "playstation";
                default:
                    assert_not_reached ();
            }
        }

        return null;
    }
#endif

#if RUNNER
    public override uint register_server (Runner runner, DBusConnection connection, string path) throws Error {
        return connection.register_object<Server> (path, new Server (runner));
    }
#endif
}
