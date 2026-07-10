// This file is part of Highscore. License: GPL-3.0-or-later

public class Highscore.PcEngine.ControllerSet : PlatformControllerSet {
    public ControllerSet (Game? game) {
        Object (game: game);
    }

    construct {
        platform = PC_ENGINE;
        n_players = Hs.PC_ENGINE_MAX_PLAYERS;

        var region = RegionUtils.get_current ();
        bool is_tg16 = region != ASIA && region != FRANCE;

        // 2 button controller
        var controller = new PlatformController (
            platform, game, "pc-engine", is_tg16 ? _("Turbo Pad") : _("PC Engine Pad")
        );
        controller.add_sections ("dpad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("Direction Key"),
            Hs.PcEngineButton.UP,
            Hs.PcEngineButton.DOWN,
            Hs.PcEngineButton.LEFT,
            Hs.PcEngineButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            "i",  _("Button I"),  Hs.PcEngineButton.I,
            "ii", _("Button II"), Hs.PcEngineButton.II,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "select", _("Select Button"), Hs.PcEngineButton.SELECT,
            "run",    _("Run Button"),    Hs.PcEngineButton.RUN,
            null
        );

        if (is_tg16)
            controller.diagram_name = "turbografx-16";

        add_controller (controller);

        // 6 button controller

        controller = new PlatformController (
            platform, game,
            "pc-engine-6button",
            _("Arcade Pad 6"),
            "platform-pc-engine-6button-symbolic"
        );
        controller.add_sections ("dpad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            controller, set_pressed,
            "dpad", _("Direction Key"),
            Hs.PcEngineButton.UP,
            Hs.PcEngineButton.DOWN,
            Hs.PcEngineButton.LEFT,
            Hs.PcEngineButton.RIGHT
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "face-buttons",
            "i",   _("Button I"),   Hs.PcEngineButton.I,
            "ii",  _("Button II"),  Hs.PcEngineButton.II,
            "iii", _("Button III"), Hs.PcEngineButton.III,
            "iv",  _("Button IV"),  Hs.PcEngineButton.IV,
            "v",   _("Button V"),   Hs.PcEngineButton.V,
            "vi",  _("Button VI"),  Hs.PcEngineButton.VI,
            null
        );
        ControlHelpers.add_buttons (
            controller, set_pressed, "menu",
            "select", _("Select Button"), Hs.PcEngineButton.SELECT,
            "run",    _("Run Button"),    Hs.PcEngineButton.RUN,
            null
        );

        add_controller (controller);

        default_controller = "pc-engine";
    }

    private static void set_pressed (Runner runner, uint player, int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->pc_engine.pad_buttons[player], button, pressed);
        });
    }
}
