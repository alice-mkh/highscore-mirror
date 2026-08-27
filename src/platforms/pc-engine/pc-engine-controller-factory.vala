// This file is part of Highscore. License: GPL-3.0-or-later

private class Highscore.PcEngine.PadController : Highscore.Controller {
    public PadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        var region = RegionUtils.get_current ();
        bool is_tg16 = region != ASIA && region != FRANCE;

        name = is_tg16 ? _("Turbo Pad") : _("PC Engine Pad");

        add_sections ("dpad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Direction Key"),
            Hs.PcEngineButton.UP,
            Hs.PcEngineButton.DOWN,
            Hs.PcEngineButton.LEFT,
            Hs.PcEngineButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "i",  _("Button I"),  Hs.PcEngineButton.I,
            "ii", _("Button II"), Hs.PcEngineButton.II,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "select", _("Select Button"), Hs.PcEngineButton.SELECT,
            "run",    _("Run Button"),    Hs.PcEngineButton.RUN,
            null
        );

        if (is_tg16)
            diagram_name = "turbografx-16";
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->pc_engine.pad_buttons[player], button, pressed);
        });
    }
}

private class Highscore.PcEngine.SixButtonPadController : Highscore.Controller {
    public SixButtonPadController (Hs.Platform platform, Game? game, Runner? runner, uint player, string id) {
        Object (platform: platform, game: game, runner: runner, player: player, id: id);
    }

    construct {
        var region = RegionUtils.get_current ();
        bool is_tg16 = region != ASIA && region != FRANCE;

        name = _("Arcade Pad 6");
        icon_name = "platform-pc-engine-6button-symbolic";

        add_sections ("dpad", "face-buttons", "menu", null);

        ControlHelpers.add_dpad (
            this, set_pressed,
            "dpad", _("Direction Key"),
            Hs.PcEngineButton.UP,
            Hs.PcEngineButton.DOWN,
            Hs.PcEngineButton.LEFT,
            Hs.PcEngineButton.RIGHT
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "face-buttons",
            "i",   _("Button I"),   Hs.PcEngineButton.I,
            "ii",  _("Button II"),  Hs.PcEngineButton.II,
            "iii", _("Button III"), Hs.PcEngineButton.III,
            "iv",  _("Button IV"),  Hs.PcEngineButton.IV,
            "v",   _("Button V"),   Hs.PcEngineButton.V,
            "vi",  _("Button VI"),  Hs.PcEngineButton.VI,
            null
        );
        ControlHelpers.add_buttons (
            this, set_pressed, "menu",
            "select", _("Select Button"), Hs.PcEngineButton.SELECT,
            "run",    _("Run Button"),    Hs.PcEngineButton.RUN,
            null
        );
    }

    private void set_pressed (int button, bool pressed) {
        runner.input_buffer.modify_input_state (state => {
            set_bit (ref state->pc_engine.pad_buttons[player], button, pressed);
        });
    }
}

public class Highscore.PcEngine.ControllerFactory : Highscore.ControllerFactory {
    public ControllerFactory (Game? game) {
        Object (game: game);
    }

    construct {
        platform = PC_ENGINE;
        n_players = Hs.PC_ENGINE_MAX_PLAYERS;

        add_controller_id ("pc-engine");
        add_controller_id ("pc-engine-6button");
    }

    protected override Highscore.Controller? create_controller (string id, Runner? runner, uint player) {
        if (id == "pc-engine")
            return new PadController (platform, game, runner, player, id);

        if (id == "pc-engine-6button")
            return new SixButtonPadController (platform, game, runner, player, id);

        return null;
    }
}
