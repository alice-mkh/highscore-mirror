// This file is part of Highscore. License: GPL-3.0-or-later

internal class Highscore.SegaSaturn.Platform : Highscore.Platform {
    construct {
        platform = SEGA_SATURN;
        id = "sega-saturn";
        name = _("Sega Saturn");
        icon_name = "platform-sega-saturn-symbolic";
        mime_types = { "application/x-cue", "application/x-mame-chd" };
        extensions = { "bin+cue", "chd" };
        filter_categories = CONSOLE;
        filter_platform = VideoFilterPlatform.SEGA_SATURN;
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

        var factory = create_controller_factory (game);
        Highscore.Controller[] ret = {};

        ret += factory.create_controller ("sega-saturn", null, 0);

        if (metadata.supports_3d_control_pad ())
            ret += factory.create_controller ("sega-saturn-3d-pad", null, 0);

        return ret;
    }

    public override string? get_effective_controller (Game game) {
        var metadata = game.metadata as Metadata;

        if (metadata.supports_3d_control_pad ()) {
            var settings = game.get_settings ().get_platform (SEGA_SATURN);

            var analog_mode = (AnalogMode) settings.get_enum ("analog-mode");

            switch (analog_mode) {
                case DIGITAL:
                    return "sega-saturn";
                case ANALOG:
                    return "sega-saturn-3d-pad";
                case AUTO:
                    var manager = InputDeviceManager.get_instance ();
                    if (manager.get_prefers_analog_sticks (0))
                        return "sega-saturn-3d-pad";
                    else
                        return "sega-saturn";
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
